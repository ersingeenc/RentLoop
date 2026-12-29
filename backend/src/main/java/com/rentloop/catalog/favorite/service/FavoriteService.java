package com.rentloop.catalog.favorite.service;

import com.rentloop.catalog.favorite.repository.FavoriteRepository;
import com.rentloop.catalog.product.dto.ProductPageResponse;
import com.rentloop.common.error.AuthException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class FavoriteService {
    private final FavoriteRepository favoriteRepository;

    public FavoriteService(FavoriteRepository favoriteRepository) {
        this.favoriteRepository = favoriteRepository;
    }

    @Transactional(readOnly = true)
    public ProductPageResponse getFavorites(long userId, int page, int size) {
        return favoriteRepository.findFavorites(userId, page, size);
    }

    @Transactional
    public void addFavorite(long userId, long productId) {
        if (!favoriteRepository.activeProductExists(productId)) {
            throw new AuthException(HttpStatus.NOT_FOUND, "PRODUCT_NOT_FOUND",
                    "Ürün bulunamadı veya artık yayında değil.");
        }
        favoriteRepository.addFavorite(userId, productId);
    }

    @Transactional
    public void removeFavorite(long userId, long productId) {
        favoriteRepository.removeFavorite(userId, productId);
    }
}
