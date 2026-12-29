package com.rentloop.user.repository;

import com.rentloop.user.dto.AccountDtos.Address;
import com.rentloop.user.dto.AccountDtos.AddressInput;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class AccountRepository {
    private final JdbcTemplate db;
    private static final RowMapper<Address> ADDRESS = (rs, n) -> new Address(
            rs.getLong("id"), rs.getString("label"), rs.getString("city"),
            rs.getString("district"), rs.getString("address_line"), rs.getBoolean("active"));

    public AccountRepository(JdbcTemplate db) { this.db = db; }

    public String phone(long uid) {
        return db.queryForObject("SELECT phone FROM users WHERE id = ?", String.class, uid);
    }

    public void update(long uid, String name, String phone) {
        db.update("UPDATE users SET full_name = ?, phone = ?, updated_at = now() WHERE id = ?",
                name, phone, uid);
    }

    public List<Address> list(long uid) {
        return db.query("SELECT * FROM addresses WHERE user_id = ? AND active ORDER BY id DESC",
                ADDRESS, uid);
    }

    public boolean lock(long uid, long id) {
        return !db.queryForList("""
                SELECT id FROM addresses WHERE id = ? AND user_id = ? AND active FOR UPDATE
                """, Long.class, id, uid).isEmpty();
    }

    public boolean inUse(long id, boolean deleting) {
        return Boolean.TRUE.equals(db.queryForObject("""
                SELECT EXISTS (
                    SELECT 1 FROM products p
                    WHERE p.address_id = ? AND (
                        (? AND p.status IN ('ACTIVE', 'HIDDEN', 'DRAFT')) OR
                        EXISTS (SELECT 1 FROM reservations r WHERE r.product_id = p.id
                                AND r.status IN ('PENDING','APPROVED','IN_USE'))))
                """, Boolean.class, id, deleting));
    }

    public Address insert(long uid, AddressInput entry) {
        return db.queryForObject("""
                INSERT INTO addresses (user_id,label,city,district,address_line)
                VALUES (?,?,?,?,?) RETURNING *
                """, ADDRESS, uid, entry.label().strip(), entry.city().strip(),
                entry.district().strip(), entry.addressLine().strip());
    }

    public Address updateAddress(long uid, long id, AddressInput entry) {
        return db.queryForObject("""
                UPDATE addresses SET label=?, city=?, district=?, address_line=?, updated_at=now()
                WHERE user_id=? AND id=? AND active RETURNING *
                """, ADDRESS, entry.label().strip(), entry.city().strip(),
                entry.district().strip(), entry.addressLine().strip(), uid, id);
    }

    public void deactivate(long uid, long id) {
        db.update("UPDATE addresses SET active=false, updated_at=now() WHERE user_id=? AND id=?",
                uid, id);
    }
}
