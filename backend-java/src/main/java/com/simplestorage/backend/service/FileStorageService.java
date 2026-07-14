package com.simplestorage.backend.service;

import com.simplestorage.backend.model.FileEntity;
import com.simplestorage.backend.repository.FileRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.*;
import java.nio.file.*;
import java.util.UUID;

@Service
public class FileStorageService {

    @Autowired
    private FileRepository fileRepository;

    @Value("${file.upload-dir}")
    private String uploadDir;

    /**
     * Save a MultipartFile to disk under {uploadDir}/{username}/{uuid}.{ext}
     * Returns the relative filePath (e.g. "alice/a3f9b2...c1.jpg")
     */
    public String store(MultipartFile file, String username) throws IOException {
        String original = file.getOriginalFilename();
        String ext = "";
        if (original != null && original.contains(".")) {
            ext = original.substring(original.lastIndexOf('.'));
        }
        // UUID without dashes = slug for URLs, file on disk keeps extension
        String slug = UUID.randomUUID().toString().replace("-", "");
        String diskName = slug + ext; // actual file on disk has extension
        String relativePath = username + File.separator + diskName;

        Path userDir = Paths.get(uploadDir, username);
        Files.createDirectories(userDir);

        Path target = userDir.resolve(diskName);
        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        return relativePath; // caller extracts slug separately
    }

    /**
     * Extract slug (UUID without extension) from a stored relativePath.
     * e.g. "alice/abc123def.jpg" -> "abc123def"
     */
    public String extractSlug(String relativePath) {
        if (relativePath == null) return null;
        String fileName = relativePath.substring(relativePath.lastIndexOf(File.separator) + 1);
        int dot = fileName.lastIndexOf('.');
        return dot > 0 ? fileName.substring(0, dot) : fileName;
    }

    /**
     * Save a MultipartFile to disk under {uploadDir}/{subdir}/{uuid}.{ext}
     * Used for profile images (avatar/banner) stored in a shared subdirectory.
     */
    public String storeWithSubdir(MultipartFile file, String subdir) throws IOException {
        String original = file.getOriginalFilename();
        String ext = "";
        if (original != null && original.contains(".")) {
            ext = original.substring(original.lastIndexOf('.'));
        }
        String slug = UUID.randomUUID().toString().replace("-", "");
        String diskName = slug + ext;
        String relativePath = subdir + File.separator + diskName;

        Path dir = Paths.get(uploadDir, subdir);
        Files.createDirectories(dir);

        Path target = dir.resolve(diskName);
        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        return relativePath;
    }

    /**
     * Get absolute Path for a stored relative filePath
     */
    public Path resolve(String filePath) {
        return Paths.get(uploadDir).resolve(filePath).normalize();
    }

    /**
     * Delete a physical file by its stored relative path
     */
    public void deletePhysical(String filePath) {
        if (filePath == null) return;
        try {
            Path p = resolve(filePath);
            Files.deleteIfExists(p);
        } catch (IOException e) {
            // Log but don't throw — DB record deletion should still proceed
            System.err.println("[FileStorage] Could not delete physical file: " + filePath + " — " + e.getMessage());
        }
    }

    /**
     * Stream a file to an output stream with optional bandwidth throttling
     */
    public void streamToOutput(FileEntity fe, OutputStream outputStream, int limitBps) throws IOException {
        // Try filesystem first (new uploads)
        if (fe.getFilePath() != null) {
            Path p = resolve(fe.getFilePath());
            if (Files.exists(p)) {
                streamFileThrottled(p, outputStream, limitBps);
                return;
            }
        }
        // Fallback: legacy BLOB data via Native Query
        byte[] legacyData = fileRepository.getLegacyData(fe.getId());
        if (legacyData != null) {
            streamBytesThrottled(legacyData, outputStream, limitBps);
            return;
        }
        throw new FileNotFoundException("File data not found for: " + fe.getOriginalName());
    }

    /** @deprecated use streamToOutput */
    public void downloadWithThrottle(FileEntity fe, OutputStream outputStream, int limitBps) throws IOException {
        streamToOutput(fe, outputStream, limitBps);
    }

    // ---- private helpers ----

    private void streamFileThrottled(Path path, OutputStream out, int limitBps) throws IOException {
        try (InputStream in = new BufferedInputStream(Files.newInputStream(path))) {
            throttle(in, out, limitBps);
        }
    }

    private void streamBytesThrottled(byte[] data, OutputStream out, int limitBps) throws IOException {
        try (InputStream in = new BufferedInputStream(new ByteArrayInputStream(data))) {
            throttle(in, out, limitBps);
        }
    }

    private void throttle(InputStream in, OutputStream out, int limitBps) throws IOException {
        byte[] buf = new byte[65536];
        int read;
        long total = 0;
        long start = System.currentTimeMillis();
        while ((read = in.read(buf)) != -1) {
            out.write(buf, 0, read);
            total += read;
            if (limitBps > 0) {
                long elapsed = System.currentTimeMillis() - start;
                if (elapsed > 0) {
                    long expected = (total * 1000L) / limitBps;
                    if (expected > elapsed) {
                        try { Thread.sleep(expected - elapsed); }
                        catch (InterruptedException e) { Thread.currentThread().interrupt(); }
                    }
                }
            }
        }
        out.flush();
    }
}
