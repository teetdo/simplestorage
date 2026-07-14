package com.simplestorage.backend.controller;

import com.simplestorage.backend.model.Log;
import com.simplestorage.backend.model.User;
import com.simplestorage.backend.repository.LogRepository;
import com.simplestorage.backend.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    @Autowired private LogRepository logRepository;
    @Autowired private UserRepository userRepository;

    @GetMapping
    @PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    public ResponseEntity<List<Log>> getMessages() {
        return ResponseEntity.ok(logRepository.findByLevelOrderByCreatedAtDesc("chat"));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    public ResponseEntity<?> sendMessage(@RequestBody Map<String, String> body) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        Log log = new Log();
        log.setMessage(body.get("message"));
        log.setUser(user);
        log.setLevel("chat");
        logRepository.save(log);
        return ResponseEntity.ok("Message sent");
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    public ResponseEntity<?> deleteMessage(@PathVariable Long id) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByUsername(username).get();
        return logRepository.findById(id).map(log -> {
            // Only the author or admin can delete
            if (log.getUser() == null ||
                (!log.getUser().getUsername().equals(username) && !user.getRole().getName().equals("admin"))) {
                return ResponseEntity.status(403).<String>body("Forbidden");
            }
            logRepository.delete(log);
            return ResponseEntity.ok("Message deleted");
        }).orElse(ResponseEntity.notFound().<String>build());
    }
}
