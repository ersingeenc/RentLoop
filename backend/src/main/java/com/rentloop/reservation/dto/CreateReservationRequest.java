package com.rentloop.reservation.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import java.time.LocalDate;

public record CreateReservationRequest(
        @NotNull @Positive Long productId,
        @NotNull LocalDate startDate,
        @NotNull LocalDate endDate) {
}
