package com.rentloop.auth.repository;

import com.rentloop.auth.dto.AuthDtos.UserSummary;
import java.sql.Timestamp;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class AuthRepository {
    private final JdbcTemplate jdbcTemplate;

    public AuthRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean existsByEmail(String email) {
        Boolean exists = jdbcTemplate.queryForObject(
                "SELECT EXISTS (SELECT 1 FROM users WHERE email = ?)",
                Boolean.class,
                email);

        return Boolean.TRUE.equals(exists);
    }

    public long createUser(String email,
                           String passwordHash,
                           String fullName) {
        Long userId = jdbcTemplate.queryForObject(
                "INSERT INTO users (email, password_hash, full_name) " +
                        "VALUES (?, ?, ?) RETURNING id",
                Long.class,
                email,
                passwordHash,
                fullName);

        return userId;
    }

    public long findRoleId(String roleCode) {
        return jdbcTemplate.queryForObject(
                "SELECT id FROM roles WHERE code = ?",
                Long.class,
                roleCode);
    }

    public void assignRole(long userId, long roleId) {
        jdbcTemplate.update(
                "INSERT INTO user_roles (user_id, role_id) VALUES (?, ?)",
                userId,
                roleId);
    }

    public LoginUser findLoginUserByEmail(String email) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT id, password_hash, status " +
                        "FROM users WHERE email = ?",
                email);

        if (rows.isEmpty()) {
            return null;
        }

        Map<String, Object> row = rows.getFirst();

        return new LoginUser(
                ((Number) row.get("id")).longValue(),
                (String) row.get("password_hash"),
                (String) row.get("status"));
    }

    public RefreshToken findRefreshTokenForUpdate(String tokenHash) {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT id, user_id, (expires_at > now()) AS not_expired, " +
                        "revoked_at FROM refresh_tokens " +
                        "WHERE token_hash = ? FOR UPDATE",
                tokenHash);

        if (rows.isEmpty()) {
            return null;
        }

        Map<String, Object> row = rows.getFirst();

        return new RefreshToken(
                ((Number) row.get("id")).longValue(),
                ((Number) row.get("user_id")).longValue(),
                Boolean.TRUE.equals(row.get("not_expired")),
                row.get("revoked_at") != null);
    }

    public String findUserStatus(long userId) {
        return jdbcTemplate.queryForObject(
                "SELECT status FROM users WHERE id = ?",
                String.class,
                userId);
    }

    public void revokeRefreshToken(long tokenId) {
        jdbcTemplate.update(
                "UPDATE refresh_tokens SET revoked_at = now() WHERE id = ?",
                tokenId);
    }

    public void revokeRefreshTokenByHash(String tokenHash) {
        jdbcTemplate.update(
                "UPDATE refresh_tokens SET revoked_at = now() " +
                        "WHERE token_hash = ? AND revoked_at IS NULL",
                tokenHash);
    }

    public void createRefreshToken(long userId,
                                   String tokenHash,
                                   Timestamp expiresAt) {
        jdbcTemplate.update(
                "INSERT INTO refresh_tokens (user_id, token_hash, expires_at) " +
                        "VALUES (?, ?, ?)",
                userId,
                tokenHash,
                expiresAt);
    }

    public UserSummary findUserSummary(long userId) {
        List<Map<String, Object>> users = jdbcTemplate.queryForList(
                "SELECT id, full_name, email, status " +
                        "FROM users WHERE id = ?",
                userId);

        if (users.isEmpty()) {
            return null;
        }

        Map<String, Object> user = users.getFirst();

        List<String> roles = jdbcTemplate.query(
                "SELECT r.code FROM roles r " +
                        "JOIN user_roles ur ON ur.role_id = r.id " +
                        "WHERE ur.user_id = ? ORDER BY r.code",
                (rs, rowNum) -> rs.getString(1),
                userId);

        List<String> permissions = jdbcTemplate.query(
                "SELECT DISTINCT p.code FROM permissions p " +
                        "JOIN role_permissions rp ON rp.permission_id = p.id " +
                        "JOIN user_roles ur ON ur.role_id = rp.role_id " +
                        "WHERE ur.user_id = ? ORDER BY p.code",
                (rs, rowNum) -> rs.getString(1),
                userId);

        return new UserSummary(
                ((Number) user.get("id")).longValue(),
                (String) user.get("full_name"),
                (String) user.get("email"),
                (String) user.get("status"),
                roles,
                permissions);
    }

    public record LoginUser(long id, String passwordHash, String status) {}

    public record RefreshToken(long id,
                               long userId,
                               boolean notExpired,
                               boolean revoked) {}
}