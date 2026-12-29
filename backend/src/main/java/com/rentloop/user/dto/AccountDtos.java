package com.rentloop.user.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.util.List;

public final class AccountDtos {
    private AccountDtos() {}

    public record Profile(long id, String fullName, String email, String phone, String status,
                          List<String> roles, List<String> permissions) {}

    public record ProfileChange(
            @NotBlank @Size(max = 100) String fullName,
            @Size(max = 25) @Pattern(regexp = "[0-9+() -]*") String phone) {}

    public record Address(long id, String label, String city, String district,
                          String addressLine, boolean active) {}

    public record AddressInput(
            @NotBlank @Size(max = 80) String label,
            @NotBlank @Size(max = 80) String city,
            @NotBlank @Size(max = 80) String district,
            @NotBlank @Size(max = 300) String addressLine) {}
}
