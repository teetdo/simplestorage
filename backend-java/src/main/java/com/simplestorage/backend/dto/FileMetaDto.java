package com.simplestorage.backend.dto;

import com.simplestorage.backend.model.FileEntity;
import java.time.LocalDateTime;

public class FileMetaDto {
    private Long id;
    private String originalName;
    private Long fileSize;
    private String mimeType;
    private String visibility;
    private String malwareStatus;
    private LocalDateTime createdAt;
    private Long folderId;
    private String ownerUsername;

    public FileMetaDto() {}

    public FileMetaDto(Long id, String originalName, Long fileSize, String mimeType, String visibility, String malwareStatus, LocalDateTime createdAt, Long folderId, String ownerUsername) {
        this.id = id;
        this.originalName = originalName;
        this.fileSize = fileSize;
        this.mimeType = mimeType;
        this.visibility = visibility;
        this.malwareStatus = malwareStatus;
        this.createdAt = createdAt;
        this.folderId = folderId;
        this.ownerUsername = ownerUsername;
    }

    public static FileMetaDto from(FileEntity fe) {
        FileMetaDto dto = new FileMetaDto();
        dto.setId(fe.getId());
        dto.setOriginalName(fe.getOriginalName());
        dto.setFileSize(fe.getFileSize());
        dto.setMimeType(fe.getMimeType());
        dto.setVisibility(fe.getVisibility());
        dto.setMalwareStatus(fe.getMalwareStatus());
        dto.setCreatedAt(fe.getCreatedAt());
        dto.setFolderId(fe.getFolder() != null ? fe.getFolder().getId() : null);
        dto.setOwnerUsername(fe.getUser() != null ? fe.getUser().getUsername() : null);
        return dto;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getOriginalName() { return originalName; }
    public void setOriginalName(String originalName) { this.originalName = originalName; }

    public Long getFileSize() { return fileSize; }
    public void setFileSize(Long fileSize) { this.fileSize = fileSize; }

    public String getMimeType() { return mimeType; }
    public void setMimeType(String mimeType) { this.mimeType = mimeType; }

    public String getVisibility() { return visibility; }
    public void setVisibility(String visibility) { this.visibility = visibility; }

    public String getMalwareStatus() { return malwareStatus; }
    public void setMalwareStatus(String malwareStatus) { this.malwareStatus = malwareStatus; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public Long getFolderId() { return folderId; }
    public void setFolderId(Long folderId) { this.folderId = folderId; }

    public String getOwnerUsername() { return ownerUsername; }
    public void setOwnerUsername(String ownerUsername) { this.ownerUsername = ownerUsername; }
}
