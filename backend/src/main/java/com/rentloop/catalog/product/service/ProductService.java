package com.rentloop.catalog.product.service;

import com.rentloop.catalog.product.dto.ProductDetailResponse;
import com.rentloop.catalog.product.dto.ProductImageContent;
import com.rentloop.catalog.product.dto.ProductPageResponse;
import com.rentloop.catalog.product.dto.ProductSummaryResponse;
import com.rentloop.catalog.product.dto.CreateProductRequest;
import com.rentloop.catalog.product.repository.ProductRepository;
import com.rentloop.common.error.AuthException;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

@Service
public class ProductService {
    private final ProductRepository productRepository;
    private final ProductImageStorageService imageStorageService;

    public ProductService(ProductRepository productRepository,
                          ProductImageStorageService imageStorageService) {
        this.productRepository = productRepository;
        this.imageStorageService = imageStorageService;
    }

    @Transactional(readOnly = true)
    public ProductPageResponse getProducts(
            String query, Long categoryId, int page, int size) {
        List<ProductSummaryResponse> items =
                productRepository.findActiveProducts(query, categoryId, page, size);
        long total = productRepository.countActiveProducts(query, categoryId);
        int totalPages = total == 0 ? 0 : (int) Math.ceil((double) total / size);

        return new ProductPageResponse(items, page, size, total, totalPages);
    }

    @Transactional(readOnly = true)
    public ProductPageResponse getOwnerProducts(long ownerId, int page, int size) {
        List<ProductSummaryResponse> items = productRepository.findOwnerProducts(ownerId, page, size);
        long total = productRepository.countOwnerProducts(ownerId);
        int totalPages = total == 0 ? 0 : (int) Math.ceil((double) total / size);
        return new ProductPageResponse(items, page, size, total, totalPages);
    }

    @Transactional(readOnly = true)
    public ProductDetailResponse getActiveProduct(long productId, long currentUserId) {
        return productRepository.findActiveProduct(productId, currentUserId);
    }

    @Transactional
    public ProductDetailResponse createProduct(long ownerId, CreateProductRequest request,
                                               MultipartFile image, Long addressId) {
        if (!productRepository.activeCategoryExists(request.categoryId())) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "INVALID_CATEGORY",
                    "Seçilen kategori kullanılamıyor.");
        }

        ProductImageStorageService.ImagePayload photo =
                imageStorageService.validateAndRead(image);

        // A KIRACI can activate the owner role as part of their first listing.
        productRepository.activateOwnerRole(ownerId);
        long productId = productRepository.createActiveProduct(
                ownerId,
                request.categoryId(),
                request.title().trim(),
                request.description().trim(),
                request.dailyPrice(),
                request.city().trim(),
                request.district().trim(),
                request.addressLine().trim(), addressId);

        String storageKey = imageStorageService.store(
                productId, photo.mimeType(), photo.bytes());
        try {
            productRepository.insertProductImage(
                    productId, storageKey, photo.mimeType(), photo.bytes().length);
            return productRepository.findActiveProduct(productId, ownerId);
        } catch (RuntimeException exception) {
            imageStorageService.deleteQuietly(storageKey);
            throw exception;
        }
    }

    @Transactional(readOnly = true)
    public ProductImageContent getActiveProductImage(long productId, long imageId) {
        ProductRepository.StoredProductImage image =
                productRepository.findActiveProductImage(productId, imageId);
        if (image == null) return null;
        return new ProductImageContent(
                imageStorageService.load(image.storageKey()), image.mimeType());
    }
}
