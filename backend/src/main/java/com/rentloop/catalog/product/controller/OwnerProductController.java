package com.rentloop.catalog.product.controller;

import com.rentloop.catalog.product.dto.CreateProductRequest;
import com.rentloop.catalog.product.dto.ProductDetailResponse;
import com.rentloop.catalog.product.dto.ProductPageResponse;
import com.rentloop.catalog.product.service.ProductService;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/owner/products")
@Validated
public class OwnerProductController {
    private final ProductService productService;

    public OwnerProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping
    public ProductPageResponse getOwnerProducts(
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @jakarta.validation.constraints.Max(100) int size,
            Authentication authentication) {
        return productService.getOwnerProducts(
                Long.parseLong(authentication.getName()), page, size);
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public ProductDetailResponse createProduct(
            @RequestParam @NotNull @Min(1) Long categoryId,
            @RequestParam @NotBlank @Size(max = 120) String title,
            @RequestParam @NotBlank @Size(max = 3000) String description,
            @RequestParam @NotNull @DecimalMin("0.01")
            @Digits(integer = 10, fraction = 2) BigDecimal dailyPrice,
            @RequestParam @NotBlank @Size(max = 80) String city,
            @RequestParam @NotBlank @Size(max = 80) String district,
            @RequestParam @NotBlank @Size(max = 300) String addressLine,
            @RequestParam(required = false) @Min(1) Long addressId,
            @RequestPart("image") MultipartFile image,
            Authentication authentication) {
        long ownerId = Long.parseLong(authentication.getName());
        CreateProductRequest request = new CreateProductRequest(
                categoryId, title, description, dailyPrice, city, district, addressLine);
        return productService.createProduct(ownerId, request, image, addressId);
    }
}
