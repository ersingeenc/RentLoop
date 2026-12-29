package com.rentloop.catalog.product.service;

import com.rentloop.common.error.AuthException;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

@Service
public class ProductImageStorageService {
    private static final long MAX_SIZE_BYTES = 5L * 1024 * 1024;

    private final Path storageRoot;

    public ProductImageStorageService(
            @Value("${rentloop.storage.product-images-dir:./uploads/products}")
            String storageDirectory) {
        this.storageRoot = Path.of(storageDirectory).toAbsolutePath().normalize();
    }

    public ImagePayload validateAndRead(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw invalidImage("Bir ürün fotoğrafı seçmelisin.");
        }
        if (file.getSize() > MAX_SIZE_BYTES) {
            throw invalidImage("Fotoğraf en fazla 5 MB olabilir.");
        }

        try {
            byte[] bytes = file.getBytes();
            String detectedType = detectSupportedImageType(bytes);
            String suppliedType = file.getContentType();
            if (suppliedType != null
                    && !"application/octet-stream".equalsIgnoreCase(suppliedType)
                    && !detectedType.equalsIgnoreCase(suppliedType)) {
                throw invalidImage("Fotoğraf dosya türü doğrulanamadı.");
            }
            return new ImagePayload(bytes, detectedType);
        } catch (IOException exception) {
            throw invalidImage("Fotoğraf okunamadı.");
        }
    }

    public String store(long productId, String mimeType, byte[] bytes) {
        String extension = "image/png".equals(mimeType) ? ".png" : ".jpg";
        String fileName = UUID.randomUUID() + extension;
        Path productDirectory = storageRoot.resolve(Long.toString(productId)).normalize();
        Path destination = productDirectory.resolve(fileName).normalize();

        if (!destination.startsWith(storageRoot)) {
            throw new IllegalStateException("Geçersiz fotoğraf yolu.");
        }

        try {
            Files.createDirectories(productDirectory);
            Files.write(destination, bytes);
            return productId + "/" + fileName;
        } catch (IOException exception) {
            throw new IllegalStateException("Ürün fotoğrafı diske kaydedilemedi.", exception);
        }
    }

    public byte[] load(String storageKey) {
        Path file = storageRoot.resolve(storageKey).normalize();
        if (!file.startsWith(storageRoot)) {
            throw new IllegalArgumentException("Geçersiz fotoğraf anahtarı.");
        }
        try {
            return Files.readAllBytes(file);
        } catch (IOException exception) {
            throw new IllegalStateException("Ürün fotoğrafı okunamadı.", exception);
        }
    }

    public void deleteQuietly(String storageKey) {
        Path file = storageRoot.resolve(storageKey).normalize();
        if (!file.startsWith(storageRoot)) return;
        try {
            Files.deleteIfExists(file);
        } catch (IOException ignored) {
            // A failed cleanup is recoverable; database state remains authoritative.
        }
    }

    private String detectSupportedImageType(byte[] bytes) {
        boolean png = bytes.length >= 8
                && (bytes[0] & 0xff) == 0x89
                && bytes[1] == 0x50 && bytes[2] == 0x4e && bytes[3] == 0x47
                && bytes[4] == 0x0d && bytes[5] == 0x0a
                && bytes[6] == 0x1a && bytes[7] == 0x0a;
        if (png) return "image/png";

        boolean jpeg = bytes.length >= 3
                && (bytes[0] & 0xff) == 0xff
                && (bytes[1] & 0xff) == 0xd8
                && (bytes[2] & 0xff) == 0xff;
        if (jpeg) return "image/jpeg";

        throw invalidImage("Yalnızca JPG veya PNG fotoğraf yükleyebilirsin.");
    }

    private AuthException invalidImage(String message) {
        return new AuthException(HttpStatus.BAD_REQUEST, "INVALID_PRODUCT_IMAGE", message);
    }

    public record ImagePayload(byte[] bytes, String mimeType) {
    }
}
