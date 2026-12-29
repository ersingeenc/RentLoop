package com.rentloop.admin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;

public final class AdminDtos {
    private AdminDtos() {}
    public record CategoryInput(@NotBlank @Size(max = 100) String name,
                                @Size(max = 255) String description, Boolean active) {}
    public record Member(long id, String fullName, String email, boolean admin, boolean moderator) {}
    public record Members(List<Member> items, boolean hasMore) {}
    public record ManagementRoles(@NotNull Boolean admin, @NotNull Boolean moderator) {}
}
