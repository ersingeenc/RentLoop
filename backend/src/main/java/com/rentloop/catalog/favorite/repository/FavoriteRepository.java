package com.rentloop.catalog.favorite.repository;

import com.rentloop.catalog.product.dto.ProductPageResponse;
import com.rentloop.catalog.product.dto.ProductSummaryResponse;
import java.util.ArrayList;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class FavoriteRepository {
    private final JdbcTemplate jdbcTemplate;

    public FavoriteRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public ProductPageResponse findFavorites(long userId, int page, int size) {
        List<Object> arguments = new ArrayList<>();
        arguments.add(userId);
        arguments.add(size);
        arguments.add((long) page * size);

        List<ProductSummaryResponse> items = jdbcTemplate.query("""
                SELECT p.id, p.title, p.daily_price, a.city, a.district,
                       p.category_id, p.status, p.owner_id, cover.id AS cover_image_id
                FROM favorites f
                JOIN products p ON p.id = f.product_id
                JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id
                LEFT JOIN LATERAL (
                    SELECT pi.id FROM product_images pi
                    WHERE pi.product_id = p.id ORDER BY pi.sort_order, pi.id LIMIT 1
                ) cover ON true
                WHERE f.user_id = ? AND p.status = 'ACTIVE' AND a.active = true
                ORDER BY f.created_at DESC, f.id DESC LIMIT ? OFFSET ?
                """, (rs, rowNum) -> {
            long productId = rs.getLong("id");
            Long coverImageId = rs.getObject("cover_image_id", Long.class);
            String coverImageUrl = coverImageId == null ? null
                    : "/api/v1/products/" + productId + "/images/" + coverImageId;
            return new ProductSummaryResponse(
                    productId,
                    rs.getString("title"),
                    rs.getBigDecimal("daily_price"),
                    rs.getString("city"),
                    rs.getString("district"),
                    rs.getLong("category_id"),
                    rs.getString("status"),
                    rs.getLong("owner_id"),
                    coverImageUrl);
        }, arguments.toArray());

        Long total = jdbcTemplate.queryForObject("""
                SELECT COUNT(*)
                FROM favorites f
                JOIN products p ON p.id = f.product_id
                JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id
                WHERE f.user_id = ? AND p.status = 'ACTIVE' AND a.active = true
                """, Long.class, userId);
        long totalElements = total == null ? 0 : total;
        int totalPages = totalElements == 0 ? 0
                : (int) Math.ceil((double) totalElements / size);
        return new ProductPageResponse(items, page, size, totalElements, totalPages);
    }

    public boolean activeProductExists(long productId) {
        Integer count = jdbcTemplate.queryForObject("""
                SELECT COUNT(*)
                FROM products p
                JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id
                WHERE p.id = ? AND p.status = 'ACTIVE' AND a.active = true
                """, Integer.class, productId);
        return count != null && count > 0;
    }

    public void addFavorite(long userId, long productId) {
        jdbcTemplate.update("""
                INSERT INTO favorites (user_id, product_id)
                VALUES (?, ?)
                ON CONFLICT (user_id, product_id) DO NOTHING
                """, userId, productId);
    }

    public void removeFavorite(long userId, long productId) {
        jdbcTemplate.update(
                "DELETE FROM favorites WHERE user_id = ? AND product_id = ?",
                userId, productId);
    }
}
