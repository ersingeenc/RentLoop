package com.rentloop.catalog.category.repository;

import com.rentloop.catalog.category.dto.CategoryResponse;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class CategoryRepository {
    private final JdbcTemplate jdbcTemplate;

    public CategoryRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<CategoryResponse> findActiveCategories() {
        return jdbcTemplate.query(
                "SELECT id, name, description, active " +
                        "FROM categories WHERE active = true ORDER BY name",
                (resultSet, rowNumber) -> new CategoryResponse(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("description"),
                        resultSet.getBoolean("active")));
    }
}
