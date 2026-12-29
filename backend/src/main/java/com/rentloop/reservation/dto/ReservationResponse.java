package com.rentloop.reservation.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public record ReservationResponse(
        long id,
        long productId,
        String productTitle,
        long renterId,
        long ownerId,
        LocalDate startDate,
        LocalDate endDate,
        BigDecimal dailyPrice,
        BigDecimal totalPrice,
        String city,
        String district,
        String status) {
}
