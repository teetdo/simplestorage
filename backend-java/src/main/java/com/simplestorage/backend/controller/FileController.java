package com.simplestorage.backend.controller;

import com.simplestorage.backend.dto.*;
import com.simplestorage.backend.model.*;
import com.simplestorage.backend.repository.*;
import com.simplestorage.backend.service.FileStorageService;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.*;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.transaction.annotation.Transactional;

import java.io.File;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/files")
public class FileController {

    @Autowired private FileRepository fileRepository;
    @Autowired private FolderRepository folderRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private FileStorageService storageService;
    @Autowired private LogRepository logRepository;

    // ─────────────────────────────────────────────────────────────────────────────
    // LIST FILES & FOLDERS
    // ─────────────────────────────────────────────────────────────────────────────

    @GetMapping
    public ResponseEntity<FileListResponse> listFiles(@RequestParam(required = false) Long folderId) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        Folder parent = folderId != null ? folderRepository.findById(folderId).orElse(null) : null;
        return ResponseEntity.ok(new FileListResponse(
            folderRepository.findByUserIdAndParentAndTrashedFalse(user.getId(), parent),
            fileRepository.findByUserIdAndFolderAndTrashedFalse(user.getId(), parent)
        ));
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // STORAGE INFO
    // ─────────────────────────────────────────────────────────────────────────────

    @GetMapping("/storage-info")
    public ResponseEntity<?> storageInfo() {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        long used = fileRepository.sumFileSizeByUserId(user.getId());
        long quota = (user.getRole() != null && user.getRole().getStorageQuotaBytes() != null)
                     ? user.getRole().getStorageQuotaBytes()
                     : 1073741824L;
        return ResponseEntity.ok(Map.of("usedBytes", used, "quotaBytes", quota));
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // TRASH
    // ─────────────────────────────────────────────────────────────────────────────

    @GetMapping("/trash")
    public ResponseEntity<?> getTrash() {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        List<FileEntity> trashedFiles = fileRepository.findByUserIdAndTrashedTrue(user.getId());
        // Only return top-level trashed folders (parent is null OR parent is not trashed)
        List<Folder> allTrashedFolders = folderRepository.findByUserIdAndTrashedTrue(user.getId());
        List<Folder> topTrashedFolders = new ArrayList<>();
        for (Folder f : allTrashedFolders) {
            if (f.getParent() == null || !f.getParent().isTrashed()) {
                topTrashedFolders.add(f);
            }
        }
        return ResponseEntity.ok(Map.of("files", trashedFiles, "folders", topTrashedFolders));
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // FOLDER CRUD
    // ─────────────────────────────────────────────────────────────────────────────

    @PostMapping("/folder")
    public ResponseEntity<?> createFolder(@RequestBody FolderRequest request) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        Folder folder = new Folder();
        folder.setName(request.getName());
        folder.setUser(user);
        if (request.getParentId() != null) {
            folder.setParent(folderRepository.findById(request.getParentId()).orElse(null));
        }
        folderRepository.save(folder);
        return ResponseEntity.ok("Folder created");
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // UPLOAD
    // ─────────────────────────────────────────────────────────────────────────────

    @PostMapping("/upload")
    public ResponseEntity<?> uploadFile(@RequestParam("file") MultipartFile file,
                                         @RequestParam(required = false) Long folderId) throws IOException {
        String originalName = file.getOriginalFilename();
        if (originalName == null) return ResponseEntity.badRequest().body(Map.of("message", "Invalid file"));

        String lower = originalName.toLowerCase();
        if (lower.endsWith(".exe") || lower.endsWith(".bat") || lower.endsWith(".sh") ||
            lower.endsWith(".msi") || lower.endsWith(".vbs") || lower.endsWith(".cmd")) {
            return ResponseEntity.badRequest().body(Map.of("message", "Executable files are not allowed."));
        }

        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();

        // Enforce per-file max size from role
        long maxSize = 104857600L;
        if (user.getRole() != null && user.getRole().getMaxFileSizeBytes() != null) {
            maxSize = user.getRole().getMaxFileSizeBytes();
        }
        if (file.getSize() > maxSize) {
            return ResponseEntity.badRequest().body(Map.of("message", "File exceeds the maximum allowed size for your role."));
        }

        // Enforce storage quota
        long quota = (user.getRole() != null && user.getRole().getStorageQuotaBytes() != null)
                     ? user.getRole().getStorageQuotaBytes()
                     : 1073741824L;
        long used = fileRepository.sumFileSizeByUserId(user.getId());
        if (used + file.getSize() > quota) {
            return ResponseEntity.badRequest().body(Map.of("message", "Storage quota exceeded. You don't have enough space."));
        }

        FileEntity fe = new FileEntity();
        fe.setOriginalName(originalName);
        fe.setFileSize(file.getSize());
        fe.setMimeType(file.getContentType());
        fe.setUser(user);
        if (folderId != null) fe.setFolder(folderRepository.findById(folderId).orElse(null));

        // Save physically and get path
        String relativePath = storageService.store(file, username);
        fe.setFilePath(relativePath);
        // storedName = UUID slug WITHOUT extension (used in public URLs)
        fe.setStoredName(storageService.extractSlug(relativePath));

        fe.setMalwareStatus("safe");
        fe.setVisibility("private");
        fileRepository.save(fe);

        com.simplestorage.backend.model.Log sysLog = new com.simplestorage.backend.model.Log();
        sysLog.setMessage("User uploaded a file: " + originalName);
        sysLog.setUser(user);
        logRepository.save(sysLog);

        return ResponseEntity.ok(Map.of("message", "File uploaded successfully", "id", fe.getId()));
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // DOWNLOAD / PREVIEW
    // ─────────────────────────────────────────────────────────────────────────────

    @Autowired private com.simplestorage.backend.security.JwtUtils jwtUtils;

    private void processDownload(FileEntity fe, jakarta.servlet.http.HttpServletRequest request, HttpServletResponse response, boolean inline) throws IOException {
        if (fe == null) { response.sendError(404); return; }
        // Block downloading trashed files
        if (fe.isTrashed()) { response.sendError(404, "File is in trash"); return; }

        String currentUsername = "anonymousUser";
        boolean isAdmin = false;

        String authHeader = request.getHeader("Authorization");
        String token = (authHeader != null && authHeader.startsWith("Bearer ")) ? authHeader.substring(7) : request.getParameter("token");

        if (token == null && request.getCookies() != null) {
            for (jakarta.servlet.http.Cookie c : request.getCookies()) {
                if ("token".equals(c.getName())) token = c.getValue();
            }
        }

        if (token != null) {
            try {
                if (jwtUtils.getUsernameFromToken(token) != null) {
                    currentUsername = jwtUtils.getUsernameFromToken(token);
                    User u = userRepository.findByUsername(currentUsername).orElse(null);
                    if (u != null && "admin".equals(u.getRole().getName())) isAdmin = true;
                }
            } catch (Exception e) {}
        } else {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            if (auth != null && auth.isAuthenticated() && !auth.getName().equals("anonymousUser")) {
                currentUsername = auth.getName();
                isAdmin = auth.getAuthorities().stream().anyMatch(a -> a.getAuthority().equals("ROLE_ADMIN"));
            }
        }

        boolean isOwner = fe.getUser().getUsername().equals(currentUsername);

        String vis = fe.getVisibility();
        if (vis == null) vis = "private";

        if (vis.equals("private")) {
            if (!isOwner && !isAdmin) { response.sendError(403, "Access denied"); return; }
        } else if (vis.equals("internal")) {
            if (currentUsername.equals("anonymousUser")) { response.sendError(401, "Login required to access this file"); return; }
        }
        // "public" allows everyone

        int bw = fe.getUser().getRole().getBandwidthLimitBps().intValue();
        response.setContentType(fe.getMimeType() != null ? fe.getMimeType() : "application/octet-stream");
        String disposition = inline ? "inline" : "attachment";
        response.setHeader(HttpHeaders.CONTENT_DISPOSITION, disposition + "; filename=\"" + fe.getOriginalName() + "\"");
        storageService.streamToOutput(fe, response.getOutputStream(), bw);
    }

    @GetMapping("/download/{id}")
    public void downloadFile(@PathVariable Long id, jakarta.servlet.http.HttpServletRequest request, HttpServletResponse response) throws IOException {
        processDownload(fileRepository.findById(id).orElse(null), request, response, false);
    }

    @GetMapping("/preview/{id}")
    public void previewFile(@PathVariable Long id, jakarta.servlet.http.HttpServletRequest request, HttpServletResponse response) throws IOException {
        processDownload(fileRepository.findById(id).orElse(null), request, response, true);
    }

    // Slug-based endpoints (UUID without extension)
    @GetMapping("/d/{slug}")
    public void downloadBySlug(@PathVariable String slug, jakarta.servlet.http.HttpServletRequest request, HttpServletResponse response) throws IOException {
        processDownload(fileRepository.findByStoredName(slug).orElse(null), request, response, false);
    }

    @GetMapping("/view/{slug}")
    public void previewBySlug(@PathVariable String slug, jakarta.servlet.http.HttpServletRequest request, HttpServletResponse response) throws IOException {
        processDownload(fileRepository.findByStoredName(slug).orElse(null), request, response, true);
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // VISIBILITY / RENAME
    // ─────────────────────────────────────────────────────────────────────────────

    @PatchMapping("/{id}/visibility")
    public ResponseEntity<?> updateVisibility(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return fileRepository.findById(id).map(fe -> {
            if (!fe.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            String vis = body.get("visibility");
            if (vis != null && (vis.equals("private") || vis.equals("public") || vis.equals("internal"))) {
                fe.setVisibility(vis);
                fileRepository.save(fe);
                return ResponseEntity.ok("Visibility updated to " + vis);
            }
            return ResponseEntity.badRequest().body("Invalid visibility mode");
        }).orElse(ResponseEntity.notFound().build());
    }

    @PatchMapping("/{id}/rename")
    public ResponseEntity<?> renameFile(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return fileRepository.findById(id).map(fe -> {
            if (!fe.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            fe.setOriginalName(body.get("name"));
            fileRepository.save(fe);
            return ResponseEntity.ok("Renamed");
        }).orElse(ResponseEntity.notFound().build());
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // MOVE (CUT/PASTE)
    // ─────────────────────────────────────────────────────────────────────────────

    @PatchMapping("/{id}/move")
    public ResponseEntity<?> moveFile(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return fileRepository.findById(id).map(fe -> {
            if (!fe.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            Object targetIdObj = body.get("targetFolderId");
            if (targetIdObj == null) {
                fe.setFolder(null); // move to root
            } else {
                Long targetFolderId = Long.valueOf(targetIdObj.toString());
                Folder target = folderRepository.findById(targetFolderId).orElse(null);
                if (target == null || !target.getUser().getUsername().equals(username)) {
                    return ResponseEntity.badRequest().body("Target folder not found or access denied");
                }
                fe.setFolder(target);
            }
            fileRepository.save(fe);
            return ResponseEntity.ok("File moved successfully");
        }).orElse(ResponseEntity.notFound().build());
    }

    @PatchMapping("/folder/{id}/move")
    public ResponseEntity<?> moveFolder(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return folderRepository.findById(id).map(f -> {
            if (!f.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            Object targetIdObj = body.get("targetFolderId");
            if (targetIdObj == null) {
                f.setParent(null);
            } else {
                Long targetFolderId = Long.valueOf(targetIdObj.toString());
                // Prevent moving folder into itself or descendant
                if (targetFolderId.equals(id)) return ResponseEntity.badRequest().body("Cannot move folder into itself");
                Folder target = folderRepository.findById(targetFolderId).orElse(null);
                if (target == null || !target.getUser().getUsername().equals(username)) {
                    return ResponseEntity.badRequest().body("Target folder not found or access denied");
                }
                f.setParent(target);
            }
            folderRepository.save(f);
            return ResponseEntity.ok("Folder moved successfully");
        }).orElse(ResponseEntity.notFound().build());
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // TRASH — SOFT DELETE
    // ─────────────────────────────────────────────────────────────────────────────

    @DeleteMapping("/{id}")
    public ResponseEntity<?> trashFile(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return fileRepository.findById(id).map(fe -> {
            if (!fe.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            fe.setTrashed(true);
            fe.setTrashedAt(LocalDateTime.now());
            fileRepository.save(fe);
            return ResponseEntity.ok("Moved to trash");
        }).orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/folder/{id}")
    @Transactional
    public ResponseEntity<?> trashFolder(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return folderRepository.findById(id).map(f -> {
            if (!f.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            recursiveTrash(f);
            return ResponseEntity.ok("Folder moved to trash");
        }).orElse(ResponseEntity.notFound().build());
    }

    private void recursiveTrash(Folder folder) {
        LocalDateTime now = LocalDateTime.now();
        folder.setTrashed(true);
        folder.setTrashedAt(now);
        folderRepository.save(folder);
        // Trash all files in folder
        List<FileEntity> files = fileRepository.findByFolder(folder);
        for (FileEntity fe : files) {
            fe.setTrashed(true);
            fe.setTrashedAt(now);
            fileRepository.save(fe);
        }
        // Recursively trash subfolders
        List<Folder> subs = folderRepository.findByParent(folder);
        for (Folder sub : subs) {
            recursiveTrash(sub);
        }
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // TRASH — RESTORE
    // ─────────────────────────────────────────────────────────────────────────────

    @PostMapping("/{id}/restore")
    public ResponseEntity<?> restoreFile(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return fileRepository.findById(id).map(fe -> {
            if (!fe.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            fe.setTrashed(false);
            fe.setTrashedAt(null);
            fileRepository.save(fe);
            return ResponseEntity.ok("File restored");
        }).orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/folder/{id}/restore")
    @Transactional
    public ResponseEntity<?> restoreFolder(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return folderRepository.findById(id).map(f -> {
            if (!f.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            recursiveRestore(f);
            return ResponseEntity.ok("Folder restored");
        }).orElse(ResponseEntity.notFound().build());
    }

    private void recursiveRestore(Folder folder) {
        folder.setTrashed(false);
        folder.setTrashedAt(null);
        folderRepository.save(folder);
        List<FileEntity> files = fileRepository.findByFolder(folder);
        for (FileEntity fe : files) {
            fe.setTrashed(false);
            fe.setTrashedAt(null);
            fileRepository.save(fe);
        }
        List<Folder> subs = folderRepository.findByParent(folder);
        for (Folder sub : subs) {
            recursiveRestore(sub);
        }
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // TRASH — PERMANENT DELETE
    // ─────────────────────────────────────────────────────────────────────────────

    @DeleteMapping("/{id}/permanent")
    public ResponseEntity<?> permanentDeleteFile(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return fileRepository.findById(id).map(fe -> {
            if (!fe.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            storageService.deletePhysical(fe.getFilePath());
            fileRepository.delete(fe);
            return ResponseEntity.ok("File permanently deleted");
        }).orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/folder/{id}/permanent")
    @Transactional
    public ResponseEntity<?> permanentDeleteFolder(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return folderRepository.findById(id).map(f -> {
            if (!f.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            recursivePermanentDelete(f);
            return ResponseEntity.ok("Folder permanently deleted");
        }).orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/trash/empty")
    @Transactional
    public ResponseEntity<?> emptyTrash() {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        List<FileEntity> trashedFiles = fileRepository.findByUserIdAndTrashedTrue(user.getId());
        for (FileEntity fe : trashedFiles) {
            storageService.deletePhysical(fe.getFilePath());
            fileRepository.delete(fe);
        }
        // Delete top-level trashed folders (cascades via recursivePermanentDelete)
        List<Folder> allTrashed = folderRepository.findByUserIdAndTrashedTrue(user.getId());
        List<Folder> topLevel = new ArrayList<>();
        for (Folder f : allTrashed) {
            if (f.getParent() == null || !f.getParent().isTrashed()) topLevel.add(f);
        }
        for (Folder f : topLevel) {
            recursivePermanentDelete(f);
        }
        return ResponseEntity.ok("Trash emptied");
    }

    private void recursivePermanentDelete(Folder folder) {
        List<FileEntity> files = fileRepository.findByFolder(folder);
        for (FileEntity fe : files) {
            storageService.deletePhysical(fe.getFilePath());
            fileRepository.delete(fe);
        }
        List<Folder> subs = folderRepository.findByParent(folder);
        for (Folder sub : subs) {
            recursivePermanentDelete(sub);
        }
        folderRepository.delete(folder);
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // RENAME FOLDER
    // ─────────────────────────────────────────────────────────────────────────────

    @PatchMapping("/folder/{id}/rename")
    public ResponseEntity<?> renameFolder(@PathVariable Long id, @RequestBody Map<String, String> body) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        return folderRepository.findById(id).map(f -> {
            if (!f.getUser().getUsername().equals(username)) return ResponseEntity.status(403).body("Forbidden");
            f.setName(body.get("name"));
            folderRepository.save(f);
            return ResponseEntity.ok("Renamed");
        }).orElse(ResponseEntity.notFound().build());
    }

    // ─────────────────────────────────────────────────────────────────────────────
    // ERROR HANDLER
    // ─────────────────────────────────────────────────────────────────────────────

    @ExceptionHandler(Exception.class)
    public ResponseEntity<?> handleException(Exception ex) {
        ex.printStackTrace();
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                             .body(Map.of("message", "Server error: " + ex.getMessage()));
    }
}
