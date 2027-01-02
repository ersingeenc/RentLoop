package com.rentloop.catalog.product.repository;

import com.rentloop.catalog.product.dto.ProductDetailResponse;
import com.rentloop.catalog.product.dto.ProductImageResponse;
import com.rentloop.catalog.product.dto.ProductSummaryResponse;
import com.rentloop.common.error.AuthException;
import org.springframework.http.HttpStatus;
import java.util.ArrayList;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class ProductRepository {
    private static final String SELECT_COLUMNS = """
            SELECT p.id, p.title, p.daily_price, a.city, a.district,
                   p.category_id, p.status, p.owner_id, cover.id AS cover_image_id
            FROM products p
            JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id
            LEFT JOIN LATERAL (
                SELECT pi.id FROM product_images pi
                WHERE pi.product_id = p.id ORDER BY pi.sort_order, pi.id LIMIT 1
            ) cover ON true
            """;

    private final JdbcTemplate jdbcTemplate;

    public ProductRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<ProductSummaryResponse> findActiveProducts(
            String query, Long categoryId, int page, int size) {
        QueryParts parts = buildFilters(query, categoryId);
        String sql = SELECT_COLUMNS + parts.whereClause()
                + " ORDER BY p.created_at DESC, p.id DESC LIMIT ? OFFSET ?";

        List<Object> args = new ArrayList<>(parts.arguments());
        args.add(size);
        args.add((long) page * size);

        return jdbcTemplate.query(sql, (rs, rowNum) -> {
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
        }, args.toArray());
    }

    public List<ProductSummaryResponse> findOwnerProducts(long ownerId, int page, int size) {
        List<Object> args = new ArrayList<>();
        args.add(ownerId);
        args.add(size);
        args.add((long) page * size);
        return jdbcTemplate.query(SELECT_COLUMNS + " WHERE p.owner_id = ? "
                        + "ORDER BY p.created_at DESC, p.id DESC LIMIT ? OFFSET ?",
                (rs, rowNum) -> {
                    long productId = rs.getLong("id");
                    Long coverImageId = rs.getObject("cover_image_id", Long.class);
                    String coverImageUrl = coverImageId == null ? null
                            : "/api/v1/products/" + productId + "/images/" + coverImageId;
                    return new ProductSummaryResponse(
                            productId, rs.getString("title"), rs.getBigDecimal("daily_price"),
                            rs.getString("city"), rs.getString("district"),
                            rs.getLong("category_id"), rs.getString("status"),
                            rs.getLong("owner_id"), coverImageUrl);
                }, args.toArray());
    }

    public long countOwnerProducts(long ownerId) {
        Long count = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM products WHERE owner_id = ?", Long.class, ownerId);
        return count == null ? 0 : count;
    }

    public long countActiveProducts(String query, Long categoryId) {
        QueryParts parts = buildFilters(query, categoryId);
        String sql = "SELECT COUNT(*) FROM products p " +
                "JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id " +
                parts.whereClause();
        Long total = jdbcTemplate.queryForObject(
                sql, Long.class, parts.arguments().toArray());
        return total == null ? 0 : total;
    }

    public ProductDetailResponse findActiveProduct(long productId, long currentUserId) {
        List<ProductDetailResponse> rows = jdbcTemplate.query(
                "SELECT p.id, p.title, p.description, p.daily_price, " +
                        "a.city, a.district, a.address_line, p.category_id, p.status, " +
                        "p.owner_id, u.full_name AS owner_display_name, u.phone AS owner_phone, " +
                        "EXISTS (SELECT 1 FROM favorites f " +
                        "WHERE f.product_id = p.id AND f.user_id = ?) AS is_favorite " +
                        "FROM products p " +
                        "JOIN addresses a ON a.id = p.address_id " +
                        "AND a.user_id = p.owner_id " +
                        "JOIN users u ON u.id = p.owner_id " +
                        "WHERE p.id = ? AND p.status = 'ACTIVE' AND a.active = true",
                (rs, rowNum) -> new ProductDetailResponse(
                        rs.getLong("id"),
                        rs.getString("title"),
                        rs.getString("description"),
                        rs.getBigDecimal("daily_price"),
                        rs.getString("city"),
                        rs.getString("district"),
                        rs.getLong("category_id"),
                        rs.getString("status"),
                        rs.getLong("owner_id"),
                        rs.getString("owner_display_name"),
                        rs.getString("owner_phone"),
                        rs.getString("address_line"),
                        rs.getBoolean("is_favorite"),
                        List.of()),
                currentUserId, productId);

        if (rows.isEmpty()) return null;
        ProductDetailResponse product = rows.getFirst();
        List<ProductImageResponse> images = findProductImages(productId);
        return new ProductDetailResponse(
                product.id(), product.title(), product.description(), product.dailyPrice(),
                product.city(), product.district(), product.categoryId(), product.status(),
                product.ownerId(), product.ownerDisplayName(), product.ownerPhone(),
                product.addressLine(), product.favorite(), images);
    }

    public List<ProductImageResponse> findProductImages(long productId) {
        return jdbcTemplate.query(
                "SELECT id, sort_order FROM product_images "
                        + "WHERE product_id = ? ORDER BY sort_order, id",
                (rs, rowNum) -> new ProductImageResponse(
                        rs.getLong("id"),
                        "/api/v1/products/" + productId + "/images/" + rs.getLong("id"),
                        rs.getInt("sort_order")),
                productId);
    }

    public void insertProductImage(long productId, String storageKey,
                                   String mimeType, long sizeBytes) {
        jdbcTemplate.update("""
                INSERT INTO product_images (product_id, storage_key, mime_type, size_bytes, sort_order)
                VALUES (?, ?, ?, ?, 0)
                """, productId, storageKey, mimeType, sizeBytes);
    }

    public StoredProductImage findActiveProductImage(long productId, long imageId) {
        List<StoredProductImage> rows = jdbcTemplate.query("""
                SELECT pi.storage_key, pi.mime_type
                FROM product_images pi
                JOIN products p ON p.id = pi.product_id
                JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id
                WHERE p.id = ? AND pi.id = ? AND p.status = 'ACTIVE' AND a.active = true
                """, (rs, rowNum) -> new StoredProductImage(
                rs.getString("storage_key"), rs.getString("mime_type")), productId, imageId);
        return rows.isEmpty() ? null : rows.getFirst();
    }

    public record StoredProductImage(String storageKey, String mimeType) {
    }

    public boolean activeCategoryExists(long categoryId) {
        return !jdbcTemplate.queryForList(
                "SELECT id FROM categories WHERE id = ? AND active FOR SHARE",
                Long.class, categoryId).isEmpty();
    }

    public void activateOwnerRole(long userId) {
        jdbcTemplate.update("""
                INSERT INTO user_roles (user_id, role_id)
                SELECT ?, id FROM roles WHERE code = 'URUN_SAHIBI'
                ON CONFLICT (user_id, role_id) DO NOTHING
                """, userId);
    }

    public long createActiveProduct(long ownerId, long categoryId, String title,
                                    String description, java.math.BigDecimal dailyPrice,
                                    String city, String district, String addressLine,
                                    Long addressId) {
        if (addressId != null) {
            if (jdbcTemplate.queryForList("""
                    SELECT id FROM addresses WHERE id=? AND user_id=? AND active FOR SHARE
                    """, Long.class, addressId, ownerId).isEmpty()) {
                throw new AuthException(HttpStatus.NOT_FOUND, "ADDRESS_NOT_FOUND",
                        "Seçilen adres artık kullanılamıyor.");
            }
        } else {
            addressId = jdbcTemplate.queryForObject("""
                INSERT INTO addresses (user_id, label, city, district, address_line, active)
                VALUES (?, 'RentLoop ilan adresi', ?, ?, ?, true)
                RETURNING id
                """, Long.class, ownerId, city, district, addressLine);
        }

        Long productId = jdbcTemplate.queryForObject("""
                INSERT INTO products (owner_id, category_id, address_id, title,
                                      description, daily_price, status)
                VALUES (?, ?, ?, ?, ?, ?, 'ACTIVE')
                RETURNING id
                """, Long.class, ownerId, categoryId, addressId, title,
                description, dailyPrice);

        if (productId == null) {
            throw new IllegalStateException("Ürün kaydı oluşturulamadı.");
        }
        return productId;
    }

    private QueryParts buildFilters(String query, Long categoryId) {
        StringBuilder where = new StringBuilder(" WHERE p.status = 'ACTIVE' AND a.active = true");
        List<Object> args = new ArrayList<>();

        if (categoryId != null) {
            where.append(" AND p.category_id = ?");
            args.add(categoryId);
        }

        if (query != null && !query.isBlank()) {
            where.append(" AND (p.title ILIKE ? OR p.description ILIKE ?)");
            String pattern = "%" + query.trim() + "%";
            args.add(pattern);
            args.add(pattern);
        }

        return new QueryParts(where.toString(), args);
    }

    private record QueryParts(String whereClause, List<Object> arguments) {}
}
