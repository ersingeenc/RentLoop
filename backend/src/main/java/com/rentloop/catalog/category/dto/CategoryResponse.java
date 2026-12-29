package com.rentloop.catalog.category.dto;

public record CategoryResponse(
        long id,
        String name,
        String description,
        boolean active) {
}
