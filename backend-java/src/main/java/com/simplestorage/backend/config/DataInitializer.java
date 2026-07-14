package com.simplestorage.backend.config;

import com.simplestorage.backend.model.Role;
import com.simplestorage.backend.model.User;
import com.simplestorage.backend.repository.RoleRepository;
import com.simplestorage.backend.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class DataInitializer implements CommandLineRunner {

    @Autowired private UserRepository userRepository;
    @Autowired private RoleRepository roleRepository;
    @Autowired private PasswordEncoder encoder;

    @Override
    public void run(String... args) {
        // Create or update roles with default limits
        ensureRole("admin",   524288000L,   10485760L,  10737418240L); // 500MB upload, 10MB/s, 10GB storage
        ensureRole("user",    104857600L,   5242880L,   1073741824L);  // 100MB upload, 5MB/s, 1GB storage
        ensureRole("guest",   10485760L,    1048576L,   104857600L);   // 10MB upload,  1MB/s, 100MB storage

        // Init Default Admin User
        if (userRepository.findByUsername("iNeQaH").isEmpty()) {
            User admin = new User();
            admin.setUsername("iNeQaH");
            admin.setPassword(encoder.encode("134666"));
            admin.setRole(roleRepository.findByName("admin").get());
            userRepository.save(admin);
        }
    }

    private void ensureRole(String name, long maxFileSize, long bandwidth, long storage) {
        Role role = roleRepository.findByName(name).orElse(new Role(name));
        // Always refresh limits to ensure NULL values get set
        if (role.getMaxFileSizeBytes() == null) role.setMaxFileSizeBytes(maxFileSize);
        if (role.getBandwidthLimitBps() == null) role.setBandwidthLimitBps(bandwidth);
        if (role.getStorageQuotaBytes() == null) role.setStorageQuotaBytes(storage);
        roleRepository.save(role);
    }
}
