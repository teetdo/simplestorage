package com.simplestorage.backend.repository;

import com.simplestorage.backend.model.Folder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDateTime;
import java.util.List;

public interface FolderRepository extends JpaRepository<Folder, Long> {
    // Normal (non-trashed) folders
    List<Folder> findByUserIdAndParentAndTrashedFalse(Long userId, Folder parent);
    List<Folder> findByUserIdAndParent(Long userId, Folder parent);
    List<Folder> findByParent(Folder parent);
    List<Folder> findByParentAndTrashedFalse(Folder parent);

    // Trash queries
    List<Folder> findByUserIdAndTrashedTrue(Long userId);
    List<Folder> findByTrashedTrueAndTrashedAtBefore(LocalDateTime cutoff);

    @Transactional
    void deleteByUserId(Long userId);
}
