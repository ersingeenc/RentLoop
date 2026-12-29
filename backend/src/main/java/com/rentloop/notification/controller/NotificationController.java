package com.rentloop.notification.controller;

import com.rentloop.notification.dto.NotificationDtos.*;
import com.rentloop.notification.service.NotificationService;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/me/notifications")
@Validated
public class NotificationController {
    private final NotificationService service;
    public NotificationController(NotificationService service) { this.service = service; }

    @GetMapping
    public Page list(Authentication auth, @RequestParam(defaultValue = "false") boolean unread,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return service.page(Long.parseLong(auth.getName()), unread, page, size);
    }

    @PatchMapping("/{id}/read")
    public Notice read(Authentication auth, @PathVariable long id) {
        return service.mark(Long.parseLong(auth.getName()), id);
    }
}
