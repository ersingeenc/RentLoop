package com.rentloop.user.controller;

import com.rentloop.user.dto.AccountDtos.*;
import com.rentloop.user.service.AccountService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/me")
public class AccountController {
    private final AccountService service;
    public AccountController(AccountService service) { this.service = service; }

    @GetMapping
    public Profile profile(Authentication auth) {
        return service.profile(Long.parseLong(auth.getName()));
    }

    @PatchMapping
    public Profile update(Authentication auth, @Valid @RequestBody ProfileChange input) {
        return service.update(Long.parseLong(auth.getName()), input);
    }

    @GetMapping("/addresses")
    public List<Address> addresses(Authentication auth) {
        return service.list(Long.parseLong(auth.getName()));
    }

    @PostMapping("/addresses")
    @ResponseStatus(HttpStatus.CREATED)
    public Address create(Authentication auth, @Valid @RequestBody AddressInput input) {
        return service.create(Long.parseLong(auth.getName()), input);
    }

    @PatchMapping("/addresses/{id}")
    public Address edit(Authentication auth, @PathVariable long id, @Valid @RequestBody AddressInput input) {
        return service.edit(Long.parseLong(auth.getName()), id, input);
    }

    @DeleteMapping("/addresses/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(Authentication auth, @PathVariable long id) {
        service.remove(Long.parseLong(auth.getName()), id);
    }
}
