package com.simplestorage.backend.controller;

import com.simplestorage.backend.model.FileEntity;
import com.simplestorage.backend.model.User;
import com.simplestorage.backend.repository.FileRepository;
import com.simplestorage.backend.repository.UserRepository;
import com.simplestorage.backend.service.FileStorageService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/profile")
public class ProfileController {

    @Autowired private UserRepository userRepository;
    @Autowired private FileRepository fileRepository;
    @Autowired private FileStorageService storageService;

    // Anyone can view a profile by username
    @GetMapping("/{username}")
    public ResponseEntity<?> getProfile(@PathVariable String username) {
        return userRepository.findByUsername(username)
                .map(u -> {
                    Map<String, Object> result = new LinkedHashMap<>();
                    result.put("id", u.getId());
                    result.put("username", u.getUsername());
                    result.put("role", u.getRole().getName());
                    result.put("avatarPath", u.getAvatarPath());
                    result.put("bannerPath", u.getBannerPath());
                    result.put("bio", u.getBio());
                    result.put("website", u.getWebsite());
                    result.put("profileBgColor", u.getProfileBgColor());
                    result.put("createdAt", u.getCreatedAt());
                    return ResponseEntity.ok(result);
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // Only a logged-in user can update their own profile
    @PutMapping("/update")
    public ResponseEntity<?> updateProfile(
            @RequestParam(required = false) String bio,
            @RequestParam(required = false) String website,
            @RequestParam(required = false) String profileBgColor,
            @RequestParam(required = false) MultipartFile avatar,
            @RequestParam(required = false) MultipartFile banner) throws IOException {

        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));

        if (bio != null) user.setBio(bio);
        if (website != null) user.setWebsite(website);
        if (profileBgColor != null) user.setProfileBgColor(profileBgColor);

        // Avatar: max 2MB, must be an image — saved to disk
        if (avatar != null && !avatar.isEmpty()) {
            if (avatar.getSize() > 2 * 1024 * 1024) {
                return ResponseEntity.badRequest().body("Avatar must be under 2MB");
            }
            String allowed = avatar.getContentType();
            if (allowed == null || !allowed.startsWith("image/")) {
                return ResponseEntity.badRequest().body("Avatar must be an image file");
            }
            // Save physically under _profile/ subdirectory
            String relativePath = storageService.storeWithSubdir(avatar, "_profile");
            FileEntity fe = new FileEntity();
            fe.setOriginalName(avatar.getOriginalFilename());
            fe.setFileSize(avatar.getSize());
            fe.setMimeType(avatar.getContentType());
            fe.setUser(user);
            fe.setVisibility("public");
            fe.setMalwareStatus("safe");
            fe.setFilePath(relativePath);
            fe.setStoredName(storageService.extractSlug(relativePath));
            fileRepository.save(fe);
            user.setAvatarPath("/api/files/view/" + fe.getStoredName());
        }

        // Banner: max 5MB, must be an image — saved to disk
        if (banner != null && !banner.isEmpty()) {
            if (banner.getSize() > 5 * 1024 * 1024) {
                return ResponseEntity.badRequest().body("Banner must be under 5MB");
            }
            String allowed = banner.getContentType();
            if (allowed == null || !allowed.startsWith("image/")) {
                return ResponseEntity.badRequest().body("Banner must be an image file");
            }
            String relativePath = storageService.storeWithSubdir(banner, "_profile");
            FileEntity fe = new FileEntity();
            fe.setOriginalName(banner.getOriginalFilename());
            fe.setFileSize(banner.getSize());
            fe.setMimeType(banner.getContentType());
            fe.setUser(user);
            fe.setVisibility("public");
            fe.setMalwareStatus("safe");
            fe.setFilePath(relativePath);
            fe.setStoredName(storageService.extractSlug(relativePath));
            fileRepository.save(fe);
            user.setBannerPath("/api/files/view/" + fe.getStoredName());
        }

        userRepository.save(user);
        return ResponseEntity.ok("Profile updated successfully");
    }
}
