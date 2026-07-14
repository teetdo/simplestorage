package com.simplestorage.backend.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "files")
public class FileEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String originalName;
    private Long fileSize;
    private String mimeType;

    // Stored filename (UUID slug without extension, used in public URLs)
    private String storedName;

    // Relative path from upload-dir root, e.g. "username/uuid.jpg"
    private String filePath;

    // LEGACY data column removed from entity to prevent eager RAM loading.
    // Native query used in FileRepository for on-demand streaming.

    @ManyToOne
    @JoinColumn(name = "folder_id")
    private Folder folder;

    @ManyToOne
    @JoinColumn(name = "user_id")
    private User user;

    // Visibility: private (owner only), internal (any logged-in), public (everyone)
    private String visibility = "private";

    // Legacy column to avoid MySQL "doesn't have a default value" error
    @Column(name = "is_public")
    private Boolean isPublic = false;

    private String malwareStatus = "pending";
    private LocalDateTime createdAt = LocalDateTime.now();

    // Trash system
    @Column(name = "trashed", nullable = false, columnDefinition = "boolean default false")
    private boolean trashed = false;

    @Column(name = "trashed_at")
    private LocalDateTime trashedAt = null;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getOriginalName() { return originalName; }
    public void setOriginalName(String originalName) { this.originalName = originalName; }

    public Long getFileSize() { return fileSize; }
    public void setFileSize(Long fileSize) { this.fileSize = fileSize; }

    public String getMimeType() { return mimeType; }
    public void setMimeType(String mimeType) { this.mimeType = mimeType; }

    public String getStoredName() { return storedName; }
    public void setStoredName(String storedName) { this.storedName = storedName; }

    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }

    public Folder getFolder() { return folder; }
    public void setFolder(Folder folder) { this.folder = folder; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    public String getVisibility() { return visibility; }
    public void setVisibility(String visibility) { this.visibility = visibility; }

    public Boolean getIsPublic() { return isPublic; }
    public void setIsPublic(Boolean isPublic) { this.isPublic = isPublic; }

    public String getMalwareStatus() { return malwareStatus; }
    public void setMalwareStatus(String malwareStatus) { this.malwareStatus = malwareStatus; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public boolean isTrashed() { return trashed; }
    public void setTrashed(boolean trashed) { this.trashed = trashed; }

    public LocalDateTime getTrashedAt() { return trashedAt; }
    public void setTrashedAt(LocalDateTime trashedAt) { this.trashedAt = trashedAt; }
}
