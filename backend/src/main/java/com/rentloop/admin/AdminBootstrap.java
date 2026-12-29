package com.rentloop.admin;

import com.rentloop.admin.service.AdminService;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Component
public class AdminBootstrap implements ApplicationRunner {
    private final AdminService service;
    public AdminBootstrap(AdminService service) { this.service = service; }

    @Override
    public void run(ApplicationArguments arguments) {
        String value = System.getenv("RENTLOOP_BOOTSTRAP_ADMIN_ID");
        if (value != null && !value.isBlank()) service.firstAdmin(Long.parseLong(value.strip()));
    }
}
