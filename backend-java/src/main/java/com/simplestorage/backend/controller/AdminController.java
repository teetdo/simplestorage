package com.simplestorage.backend.controller;

import com.simplestorage.backend.model.Log;
import com.simplestorage.backend.model.Role;
import com.simplestorage.backend.model.User;
import com.simplestorage.backend.repository.LogRepository;
import com.simplestorage.backend.repository.RoleRepository;
import com.simplestorage.backend.repository.UserRepository;
import com.simplestorage.backend.repository.FileRepository;
import com.simplestorage.backend.repository.FolderRepository;
import com.simplestorage.backend.repository.PostRepository;
import com.simplestorage.backend.service.FileStorageService;
import com.simplestorage.backend.model.FileEntity;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.io.File;
import java.lang.management.*;
import java.util.*;

import org.springframework.transaction.annotation.Transactional;

@RestController
@RequestMapping("/api/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    @Autowired private UserRepository userRepository;
    @Autowired private RoleRepository roleRepository;
    @Autowired private LogRepository logRepository;
    @Autowired private FileRepository fileRepository;
    @Autowired private FolderRepository folderRepository;
    @Autowired private PostRepository postRepository;
    @Autowired private FileStorageService storageService;

    @GetMapping("/stats")
    public ResponseEntity<?> getStats() {
        OperatingSystemMXBean osBean = ManagementFactory.getOperatingSystemMXBean();
        MemoryMXBean memBean = ManagementFactory.getMemoryMXBean();

        long usedHeap = memBean.getHeapMemoryUsage().getUsed();
        long maxHeap = memBean.getHeapMemoryUsage().getMax();
        File root = new File("E:\\ServerData");
        if (!root.exists()) root.mkdirs();
        long totalDisk = root.getTotalSpace();
        long freeDisk = root.getFreeSpace();
        long usedDisk = totalDisk - freeDisk;

        Map<String, Object> stats = new LinkedHashMap<>();
        double load = osBean.getSystemLoadAverage();
        stats.put("cpu", String.format("%.1f", load >= 0 ? Math.min(load * 25, 100) : 0));
        stats.put("ramUsed", String.format("%.0f", (double) usedHeap / (1024 * 1024)));
        stats.put("ramMax", String.format("%.0f", (double) maxHeap / (1024 * 1024)));
        stats.put("diskUsed", String.format("%.2f", (double) usedDisk / (1024 * 1024 * 1024)));
        stats.put("diskTotal", String.format("%.2f", (double) totalDisk / (1024 * 1024 * 1024)));
        stats.put("platform", osBean.getName() + " " + osBean.getArch());
        return ResponseEntity.ok(stats);
    }

    // ---------- Role Limits ----------
    @GetMapping("/role-limits")
    public ResponseEntity<?> getRoleLimits() {
        List<Role> roles = roleRepository.findAll();
        List<Map<String, Object>> result = new ArrayList<>();
        roles.forEach(r -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", r.getId());
            m.put("name", r.getName());
            long maxFileSize = r.getMaxFileSizeBytes() != null ? r.getMaxFileSizeBytes() : 104857600L;
            long bandwidth   = r.getBandwidthLimitBps() != null ? r.getBandwidthLimitBps() : 5242880L;
            long storage     = r.getStorageQuotaBytes() != null ? r.getStorageQuotaBytes() : 1073741824L;
            m.put("maxFileSizeMb",    maxFileSize / (1024 * 1024));
            m.put("bandwidthLimitMbs", bandwidth  / (1024 * 1024));
            m.put("storageQuotaGb",   storage     / (1024 * 1024 * 1024));
            result.add(m);
        });
        return ResponseEntity.ok(result);
    }

    @PutMapping("/role-limits/{roleName}")
    public ResponseEntity<?> updateRoleLimits(@PathVariable String roleName,
                                               @RequestBody Map<String, Object> body) {
        return roleRepository.findByName(roleName).map(r -> {
            if (body.containsKey("maxFileSizeMb"))
                r.setMaxFileSizeBytes(((Number) body.get("maxFileSizeMb")).longValue() * 1024 * 1024);
            if (body.containsKey("bandwidthLimitMbs"))
                r.setBandwidthLimitBps(((Number) body.get("bandwidthLimitMbs")).longValue() * 1024 * 1024);
            if (body.containsKey("storageQuotaGb"))
                r.setStorageQuotaBytes(((Number) body.get("storageQuotaGb")).longValue() * 1024 * 1024 * 1024);
            roleRepository.save(r);
            return ResponseEntity.ok(Map.of("message", "Limits updated for role: " + roleName));
        }).orElse(ResponseEntity.notFound().build());
    }

    // ---------- Users ----------
    @GetMapping("/users")
    public ResponseEntity<?> getUsers() {
        List<User> users = userRepository.findAll();
        List<Map<String, Object>> result = new ArrayList<>();
        users.forEach(u -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", u.getId());
            m.put("username", u.getUsername());
            m.put("role", u.getRole().getName());
            m.put("createdAt", u.getCreatedAt());
            result.add(m);
        });
        return ResponseEntity.ok(result);
    }

    @PatchMapping("/users/{id}/role")
    public ResponseEntity<?> changeUserRole(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return userRepository.findById(id).map(u -> {
            return roleRepository.findByName(body.get("role")).map(r -> {
                u.setRole(r);
                userRepository.save(u);
                return ResponseEntity.ok("Role updated");
            }).orElse(ResponseEntity.badRequest().<String>body("Role not found"));
        }).orElse(ResponseEntity.notFound().<String>build());
    }

    @DeleteMapping("/users/{id}")
    @Transactional
    public ResponseEntity<?> deleteUser(@PathVariable Long id) {
        return userRepository.findById(id).map(user -> {
            // 1. Delete files physically first
            List<FileEntity> userFiles = fileRepository.findByUserId(id);
            userFiles.forEach(f -> storageService.deletePhysical(f.getFilePath()));

            // 2. Delete database records
            logRepository.deleteByUserId(id);
            postRepository.deleteByAuthorId(id);
            fileRepository.deleteByUserId(id);
            
            // Clear folder hierarchy to avoid FK violations during batch delete
            List<com.simplestorage.backend.model.Folder> folders = folderRepository.findByUserIdAndParent(id, null); // This is just one way, better is:
            folderRepository.findAll().stream()
                .filter(f -> f.getUser().getId().equals(id))
                .forEach(f -> { f.setParent(null); folderRepository.save(f); });
            
            folderRepository.deleteByUserId(id);
            
            userRepository.delete(user);

            // 3. Delete user directory physically
            try {
                java.nio.file.Path userDir = storageService.resolve(user.getUsername());
                if (java.nio.file.Files.exists(userDir)) {
                    try (java.util.stream.Stream<java.nio.file.Path> walk = java.nio.file.Files.walk(userDir)) {
                        walk.sorted(java.util.Comparator.reverseOrder())
                            .map(java.nio.file.Path::toFile)
                            .forEach(File::delete);
                    }
                }
            } catch (Exception e) {
                System.err.println("Could not delete user directory: " + e.getMessage());
            }

            return ResponseEntity.ok("User and all data deleted");
        }).orElse(ResponseEntity.notFound().build());
    }

    // ---------- Logs ----------
    @GetMapping("/logs")
    public ResponseEntity<?> getLogs() {
        return ResponseEntity.ok(logRepository.findTop50ByLevelNotOrderByCreatedAtDesc("chat"));
    }

    // ---------- Migration ----------
    @PostMapping("/migrate-slugs")
    @Transactional
    public ResponseEntity<?> migrateSlugs() {
        List<FileEntity> files = fileRepository.findAll();
        int count = 0;
        for (FileEntity fe : files) {
            String currentStored = fe.getStoredName();
            if (currentStored != null && currentStored.contains(".")) {
                // If storedName contains a dot, it likely has an extension.
                // We use the same extraction logic as storageService.
                String slug = storageService.extractSlug(fe.getFilePath());
                if (slug != null && !slug.equals(currentStored)) {
                    fe.setStoredName(slug);
                    fileRepository.save(fe);
                    count++;
                }
            }
        }
        return ResponseEntity.ok(Map.of("message", "Successfully migrated " + count + " files to clean slug format."));
    }
}
