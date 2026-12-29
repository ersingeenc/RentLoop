package com.rentloop.reservation.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.util.List;

public record ReservationDetails(ReservationResponse reservation, String addressLine,
                                 List<Event> history) {
    public record Event(String fromStatus, String toStatus, String reason, Instant createdAt) {}
    public record Reason(@NotBlank @Size(max = 255) String reason) {}
}
