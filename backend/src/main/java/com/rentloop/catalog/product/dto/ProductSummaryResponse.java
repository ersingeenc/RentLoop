package com.rentloop.catalog.product.dto;

import java.math.BigDecimal;

public record ProductSummaryResponse(
        long id,
        String title,
        BigDecimal dailyPrice,
        String city,
        String district,
        long categoryId,
        String status,
        long ownerId,
        String coverImageUrl) {
}
