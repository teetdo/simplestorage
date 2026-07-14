package com.simplestorage.backend.repository;

import com.simplestorage.backend.model.FileEntity;
import com.simplestorage.backend.model.Folder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDateTime;
import java.util.List;

public interface FileRepository extends JpaRepository<FileEntity, Long> {
    // Normal (non-trashed) files
    List<FileEntity> findByUserIdAndFolderAndTrashedFalse(Long userId, Folder folder);
    List<FileEntity> findByUserIdAndFolder(Long userId, Folder folder);
    List<FileEntity> findByFolder(Folder folder);
    List<FileEntity> findByUserId(Long userId);
    java.util.Optional<FileEntity> findByStoredName(String storedName);
    
    // Native query to load legacy BLOB data on-demand, preventing RAM overflow
    @Query(value = "SELECT data FROM files WHERE id = :id", nativeQuery = true)
    byte[] getLegacyData(@Param("id") Long id);

    // Trash queries
    List<FileEntity> findByUserIdAndTrashedTrue(Long userId);
    List<FileEntity> findByTrashedTrueAndTrashedAtBefore(LocalDateTime cutoff);
    List<FileEntity> findByFolderAndTrashedFalse(Folder folder);

    // Storage quota
    @Query("SELECT COALESCE(SUM(f.fileSize), 0) FROM FileEntity f WHERE f.user.id = :userId AND f.trashed = false")
    long sumFileSizeByUserId(@Param("userId") Long userId);

    @Transactional
    void deleteByUserId(Long userId);
    @Transactional
    void deleteByFolder(Folder folder);
}
