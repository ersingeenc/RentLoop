package com.rentloop.catalog.product.dto;

import java.math.BigDecimal;
import java.util.List;

public record ProductDetailResponse(
        long id,
        String title,
        String description,
        BigDecimal dailyPrice,
        String city,
        String district,
        long categoryId,
        String status,
        long ownerId,
        String ownerDisplayName,
        String ownerPhone,
        String addressLine,
        boolean favorite,
        List<ProductImageResponse> images) {
}
