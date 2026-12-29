package com.rentloop.catalog.product.dto;

import java.util.List;

public record ProductPageResponse(
        List<ProductSummaryResponse> items,
        int page,
        int size,
        long totalElements,
        int totalPages) {
}
