package com.simplestorage.backend.model;

import jakarta.persistence.*;


@Entity
@Table(name = "roles")
public class Role {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(unique = true, nullable = false)
    private String name;

    // Per-role limits
    private Long maxFileSizeBytes = 104857600L;    // 100 MB default
    private Long bandwidthLimitBps = 5242880L;     // 5 MB/s default
    private Long storageQuotaBytes = 1073741824L;  // 1 GB default

    public Role(String name) {
        this.name = name;
    }

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public Long getMaxFileSizeBytes() { return maxFileSizeBytes; }
    public void setMaxFileSizeBytes(Long maxFileSizeBytes) { this.maxFileSizeBytes = maxFileSizeBytes; }

    public Long getBandwidthLimitBps() { return bandwidthLimitBps; }
    public void setBandwidthLimitBps(Long bandwidthLimitBps) { this.bandwidthLimitBps = bandwidthLimitBps; }

    public Long getStorageQuotaBytes() { return storageQuotaBytes; }
    public void setStorageQuotaBytes(Long storageQuotaBytes) { this.storageQuotaBytes = storageQuotaBytes; }
}
