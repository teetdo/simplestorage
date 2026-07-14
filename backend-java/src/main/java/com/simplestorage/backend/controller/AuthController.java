package com.simplestorage.backend.controller;

import com.simplestorage.backend.dto.*;
import com.simplestorage.backend.model.Role;
import com.simplestorage.backend.model.User;
import com.simplestorage.backend.repository.RoleRepository;
import com.simplestorage.backend.repository.UserRepository;
import com.simplestorage.backend.security.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private AuthenticationManager authenticationManager;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private PasswordEncoder encoder;

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private com.simplestorage.backend.repository.LogRepository logRepository;

    @PostMapping("/login")
    public ResponseEntity<?> authenticateUser(@RequestBody LoginRequest loginRequest) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(loginRequest.getUsername(), loginRequest.getPassword()));

        SecurityContextHolder.getContext().setAuthentication(authentication);
        String jwt = jwtUtils.generateToken((org.springframework.security.core.userdetails.UserDetails) authentication.getPrincipal());

        User user = userRepository.findByUsername(loginRequest.getUsername()).get();
        UserDto userDto = new UserDto(user.getId(), user.getUsername(), user.getRole().getName());

        com.simplestorage.backend.model.Log sysLog = new com.simplestorage.backend.model.Log();
        sysLog.setMessage("User logged in: " + user.getUsername());
        sysLog.setUser(user);
        logRepository.save(sysLog);

        org.springframework.http.ResponseCookie cookie = org.springframework.http.ResponseCookie.from("token", jwt).path("/").httpOnly(false).maxAge(86400).build();

        return ResponseEntity.ok()
                .header(org.springframework.http.HttpHeaders.SET_COOKIE, cookie.toString())
                .body(new AuthResponse(jwt, userDto));
    }

    @PostMapping("/register")
    public ResponseEntity<?> registerUser(@RequestBody RegisterRequest signUpRequest) {
        if (userRepository.findByUsername(signUpRequest.getUsername()).isPresent()) {
            return ResponseEntity.badRequest().body(java.util.Map.of("message", "Error: Username is already taken!"));
        }

        User user = new User();
        user.setUsername(signUpRequest.getUsername());
        user.setPassword(encoder.encode(signUpRequest.getPassword()));

        Role userRole = roleRepository.findByName("guest")
                .orElseGet(() -> roleRepository.save(new Role("guest")));
        user.setRole(userRole);

        userRepository.save(user);

        com.simplestorage.backend.model.Log sysLog = new com.simplestorage.backend.model.Log();
        sysLog.setMessage("New user registered: " + user.getUsername());
        sysLog.setUser(user);
        logRepository.save(sysLog);

        return ResponseEntity.ok(java.util.Map.of("message", "User registered successfully!"));
    }
}
