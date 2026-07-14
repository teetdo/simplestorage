package com.simplestorage.backend.service;

import com.simplestorage.backend.model.FileEntity;
import com.simplestorage.backend.repository.FileRepository;
import com.simplestorage.backend.repository.FolderRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Automatically purges files and folders that have been in the trash for more than 30 days.
 * Runs daily at 2:00 AM.
 */
@Component
public class TrashCleanupScheduler {

    @Autowired private FileRepository fileRepository;
    @Autowired private FolderRepository folderRepository;
    @Autowired private FileStorageService storageService;

    @Scheduled(cron = "0 0 2 * * *")
    @Transactional
    public void purgeExpiredTrash() {
        LocalDateTime cutoff = LocalDateTime.now().minusDays(30);

        // Purge expired files
        List<com.simplestorage.backend.model.FileEntity> expiredFiles =
                fileRepository.findByTrashedTrueAndTrashedAtBefore(cutoff);
        for (com.simplestorage.backend.model.FileEntity fe : expiredFiles) {
            storageService.deletePhysical(fe.getFilePath());
            fileRepository.delete(fe);
        }
        System.out.println("[TrashCleanup] Purged " + expiredFiles.size() + " expired files from trash.");

        // Purge expired folders (only top-level to avoid double-delete of children)
        List<com.simplestorage.backend.model.Folder> expiredFolders =
                folderRepository.findByTrashedTrueAndTrashedAtBefore(cutoff);
        int purgedFolders = 0;
        for (com.simplestorage.backend.model.Folder f : expiredFolders) {
            // Only process top-level expired folders (parent is null or parent is NOT in the expired list)
            if (f.getParent() == null || !f.getParent().isTrashed()) {
                recursivePurge(f);
                purgedFolders++;
            }
        }
        System.out.println("[TrashCleanup] Purged " + purgedFolders + " expired folders from trash.");
    }

    private void recursivePurge(com.simplestorage.backend.model.Folder folder) {
        // Delete all files in folder
        List<com.simplestorage.backend.model.FileEntity> files = fileRepository.findByFolder(folder);
        for (com.simplestorage.backend.model.FileEntity fe : files) {
            storageService.deletePhysical(fe.getFilePath());
            fileRepository.delete(fe);
        }
        // Recurse into subfolders
        List<com.simplestorage.backend.model.Folder> subs = folderRepository.findByParent(folder);
        for (com.simplestorage.backend.model.Folder sub : subs) {
            recursivePurge(sub);
        }
        folderRepository.delete(folder);
    }
}
