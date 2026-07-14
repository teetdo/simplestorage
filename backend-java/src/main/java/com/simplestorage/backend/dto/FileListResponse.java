package com.simplestorage.backend.dto;

import java.util.List;
import com.simplestorage.backend.model.FileEntity;
import com.simplestorage.backend.model.Folder;

public class FileListResponse {
    private List<Folder> folders;
    private List<FileEntity> files;

    public FileListResponse() {}
    public FileListResponse(List<Folder> folders, List<FileEntity> files) { this.folders = folders; this.files = files; }

    public List<Folder> getFolders() { return folders; }
    public void setFolders(List<Folder> folders) { this.folders = folders; }

    public List<FileEntity> getFiles() { return files; }
    public void setFiles(List<FileEntity> files) { this.files = files; }
}
