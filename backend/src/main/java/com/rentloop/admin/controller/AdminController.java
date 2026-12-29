package com.rentloop.admin.controller;

import com.rentloop.admin.dto.AdminDtos.*;
import com.rentloop.admin.service.AdminService;
import com.rentloop.catalog.category.dto.CategoryResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/admin")
@Validated
public class AdminController {
    private final AdminService admin;
    public AdminController(AdminService admin) { this.admin = admin; }

    @GetMapping("/categories")
    public List<CategoryResponse> categories() { return admin.categories(); }

    @PostMapping("/categories")
    @ResponseStatus(HttpStatus.CREATED)
    public CategoryResponse create(@Valid @RequestBody CategoryInput input) {
        return admin.save(null, input);
    }

    @PatchMapping("/categories/{id}")
    public CategoryResponse update(@PathVariable long id, @Valid @RequestBody CategoryInput input) {
        return admin.save(id, input);
    }

    @DeleteMapping("/categories/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deactivate(@PathVariable long id) { admin.deactivate(id); }

    @GetMapping("/users")
    public Members users(@RequestParam(defaultValue = "") @Size(max = 254) String q,
                         @RequestParam(defaultValue = "0") @Min(0) int page) {
        return admin.users(q, page);
    }

    @PutMapping("/users/{id}/roles")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void roles(@PathVariable long id, @Valid @RequestBody ManagementRoles body, Authentication auth) {
        admin.changeRoles(Long.parseLong(auth.getName()), id, body);
    }
}
