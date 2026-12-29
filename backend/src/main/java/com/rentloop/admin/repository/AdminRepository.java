package com.rentloop.admin.repository;

import com.rentloop.admin.dto.AdminDtos.*;
import com.rentloop.catalog.category.dto.CategoryResponse;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class AdminRepository {
    private final JdbcTemplate db;
    public AdminRepository(JdbcTemplate db) { this.db = db; }

    private static final RowMapper<CategoryResponse> CATEGORY = (rs, i) -> new CategoryResponse(
            rs.getLong("id"), rs.getString("name"), rs.getString("description"), rs.getBoolean("active"));

    public List<CategoryResponse> categories() {
        return db.query("SELECT * FROM categories ORDER BY active DESC, name, id", CATEGORY);
    }

    public CategoryResponse lockCategory(long id) {
        return db.query("SELECT * FROM categories WHERE id=? FOR UPDATE", CATEGORY, id)
                .stream().findFirst().orElse(null);
    }

    public boolean linked(long id) {
        return Boolean.TRUE.equals(db.queryForObject("""
                SELECT EXISTS (SELECT 1 FROM products WHERE category_id=? AND status <> 'ARCHIVED')
                """, Boolean.class, id));
    }

    public CategoryResponse save(Long id, CategoryInput input, boolean active) {
        String name = input.name().strip();
        String description = input.description() == null ? "" : input.description().strip();
        if (id == null) {
            return db.queryForObject("""
                    INSERT INTO categories(name,description,active) VALUES (?,?,?) RETURNING *
                    """, CATEGORY, name, description, active);
        }
        return db.queryForObject("""
                UPDATE categories SET name=?, description=?, active=?, updated_at=now()
                WHERE id=? RETURNING *
                """, CATEGORY, name, description, active, id);
    }

    public List<Member> users(String query, int page) {
        String like = "%" + query.strip() + "%";
        return db.query("""
                SELECT u.id, u.full_name, u.email, bool_or(r.code='ADMIN'), bool_or(r.code='MODERATOR')
                FROM users u JOIN user_roles ur ON ur.user_id=u.id JOIN roles r ON r.id=ur.role_id
                WHERE u.status='ACTIVE' AND (u.email ILIKE ? OR u.full_name ILIKE ?)
                GROUP BY u.id ORDER BY u.id LIMIT 21 OFFSET ?
                """, (rs, i) -> new Member(rs.getLong(1), rs.getString(2), rs.getString(3),
                rs.getBoolean(4), rs.getBoolean(5)), like, like, page * 20L);
    }

    public void lockAdminRole() {
        db.queryForObject("SELECT id FROM roles WHERE code='ADMIN' FOR UPDATE", Long.class);
    }

    public boolean activeUser(long uid) {
        return !db.queryForList("SELECT id FROM users WHERE id=? AND status='ACTIVE' FOR UPDATE",
                Long.class, uid).isEmpty();
    }

    public boolean isAdmin(long uid) {
        return Boolean.TRUE.equals(db.queryForObject("""
                SELECT EXISTS (SELECT 1 FROM user_roles ur JOIN roles r ON r.id=ur.role_id
                    JOIN users u ON u.id=ur.user_id WHERE u.id=? AND u.status='ACTIVE' AND r.code='ADMIN')
                """, Boolean.class, uid));
    }

    public void role(long uid, String code, boolean add) {
        if (add) {
            db.update("""
                    INSERT INTO user_roles(user_id,role_id) SELECT ?,id FROM roles WHERE code=?
                    ON CONFLICT DO NOTHING
                    """, uid, code);
        } else {
            db.update("DELETE FROM user_roles WHERE user_id=? AND role_id=(SELECT id FROM roles WHERE code=?)",
                    uid, code);
        }
    }

    public void bootstrap(long uid) {
        db.update("""
                INSERT INTO user_roles(user_id,role_id)
                SELECT u.id, r.id FROM users u CROSS JOIN roles r
                WHERE u.id=? AND u.status='ACTIVE' AND r.code='ADMIN'
                  AND NOT EXISTS (SELECT 1 FROM user_roles ur WHERE ur.role_id=r.id)
                ON CONFLICT DO NOTHING
                """, uid);
    }
}
