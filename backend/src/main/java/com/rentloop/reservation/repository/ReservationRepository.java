package com.rentloop.reservation.repository;

import com.rentloop.reservation.dto.ReservationResponse;
import com.rentloop.reservation.dto.ReservationDetails;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class ReservationRepository {
    private final JdbcTemplate jdbcTemplate;

    public ReservationRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public RentalProduct lockActiveProduct(long productId) {
        List<RentalProduct> rows = jdbcTemplate.query("""
                SELECT p.id, p.owner_id, p.daily_price, a.city, a.district, a.address_line
                FROM products p
                JOIN addresses a ON a.id = p.address_id AND a.user_id = p.owner_id
                WHERE p.id = ? AND p.status = 'ACTIVE' AND a.active = true
                FOR UPDATE OF p FOR SHARE OF a
                """, (rs, rowNum) -> new RentalProduct(
                rs.getLong("id"), rs.getLong("owner_id"), rs.getBigDecimal("daily_price"),
                rs.getString("city"), rs.getString("district"), rs.getString("address_line")),
                productId);
        return rows.isEmpty() ? null : rows.getFirst();
    }

    public boolean hasApprovedConflict(long productId, LocalDate start, LocalDate end) {
        Integer count = jdbcTemplate.queryForObject("""
                SELECT COUNT(*) FROM reservations
                WHERE product_id = ? AND status IN ('APPROVED', 'IN_USE')
                  AND start_date < ? AND ? < end_date
                """, Integer.class, productId, end, start);
        return count != null && count > 0;
    }

    public boolean hasBlockConflict(long productId, LocalDate start, LocalDate end) {
        Integer count = jdbcTemplate.queryForObject("""
                SELECT COUNT(*) FROM availability_blocks
                WHERE product_id = ? AND start_date < ? AND ? < end_date
                """, Integer.class, productId, end, start);
        return count != null && count > 0;
    }

    public long insertReservation(long productId, long renterId, long ownerId,
                                  LocalDate start, LocalDate end, BigDecimal dailyPrice,
                                  BigDecimal total, String city, String district,
                                  String addressLine) {
        return jdbcTemplate.queryForObject("""
                INSERT INTO reservations
                    (product_id, renter_id, owner_id, start_date, end_date,
                     daily_price_snapshot, total_price, city_snapshot, district_snapshot,
                     address_snapshot, status)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')
                RETURNING id
                """, Long.class, productId, renterId, ownerId, start, end, dailyPrice,
                total, city, district, addressLine);
    }

    public void insertHistory(long reservationId, String fromStatus, String toStatus,
                              Long changedBy, String reason) {
        jdbcTemplate.update("""
                INSERT INTO reservation_status_history
                    (reservation_id, from_status, to_status, changed_by, reason)
                VALUES (?, ?, ?, ?, ?)
                """, reservationId, fromStatus, toStatus, changedBy, reason);
    }

    public ReservationResponse findById(long reservationId) {
        List<ReservationResponse> rows = jdbcTemplate.query("""
                SELECT r.id, r.product_id, p.title, r.renter_id, r.owner_id,
                       r.start_date, r.end_date, r.daily_price_snapshot, r.total_price,
                       r.city_snapshot, r.district_snapshot, r.status
                FROM reservations r JOIN products p ON p.id = r.product_id
                WHERE r.id = ?
                """, (rs, rowNum) -> new ReservationResponse(
                rs.getLong("id"), rs.getLong("product_id"), rs.getString("title"),
                rs.getLong("renter_id"), rs.getLong("owner_id"),
                rs.getDate("start_date").toLocalDate(), rs.getDate("end_date").toLocalDate(),
                rs.getBigDecimal("daily_price_snapshot"), rs.getBigDecimal("total_price"),
                rs.getString("city_snapshot"), rs.getString("district_snapshot"),
                rs.getString("status")), reservationId);
        return rows.isEmpty() ? null : rows.getFirst();
    }

    public List<ReservationResponse> findForRenter(long userId) {
        return findList("r.renter_id", userId);
    }

    public List<ReservationResponse> findForOwner(long userId) {
        return findList("r.owner_id", userId);
    }

    private List<ReservationResponse> findList(String userColumn, long userId) {
        return jdbcTemplate.query("""
                SELECT r.id, r.product_id, p.title, r.renter_id, r.owner_id,
                       r.start_date, r.end_date, r.daily_price_snapshot, r.total_price,
                       r.city_snapshot, r.district_snapshot, r.status
                FROM reservations r JOIN products p ON p.id = r.product_id
                WHERE %s = ? ORDER BY r.created_at DESC, r.id DESC
                """.formatted(userColumn), (rs, rowNum) -> new ReservationResponse(
                rs.getLong("id"), rs.getLong("product_id"), rs.getString("title"),
                rs.getLong("renter_id"), rs.getLong("owner_id"),
                rs.getDate("start_date").toLocalDate(), rs.getDate("end_date").toLocalDate(),
                rs.getBigDecimal("daily_price_snapshot"), rs.getBigDecimal("total_price"),
                rs.getString("city_snapshot"), rs.getString("district_snapshot"),
                rs.getString("status")), userId);
    }

    public ReservationResponse lockReservation(long reservationId) {
        List<ReservationResponse> rows = jdbcTemplate.query("""
                SELECT r.id, r.product_id, p.title, r.renter_id, r.owner_id,
                       r.start_date, r.end_date, r.daily_price_snapshot, r.total_price,
                       r.city_snapshot, r.district_snapshot, r.status
                FROM reservations r JOIN products p ON p.id = r.product_id
                WHERE r.id = ? FOR UPDATE OF r
                """, (rs, rowNum) -> new ReservationResponse(
                rs.getLong("id"), rs.getLong("product_id"), rs.getString("title"),
                rs.getLong("renter_id"), rs.getLong("owner_id"),
                rs.getDate("start_date").toLocalDate(), rs.getDate("end_date").toLocalDate(),
                rs.getBigDecimal("daily_price_snapshot"), rs.getBigDecimal("total_price"),
                rs.getString("city_snapshot"), rs.getString("district_snapshot"),
                rs.getString("status")), reservationId);
        return rows.isEmpty() ? null : rows.getFirst();
    }

    public ReservationDetails details(long uid, long id) {
        // Keep the address decision and status on the same locked row.
        var rows = jdbcTemplate.query("""
                SELECT CASE WHEN status IN ('APPROVED','IN_USE') THEN address_snapshot END AS line
                FROM reservations WHERE id=? AND (owner_id=? OR renter_id=?) FOR SHARE
                """, (rs, n) -> rs.getString("line"), id, uid, uid);
        if (rows.isEmpty()) return null;
        var events = jdbcTemplate.query("""
                SELECT from_status,to_status,reason,created_at FROM reservation_status_history
                WHERE reservation_id=? ORDER BY id
                """, (rs, n) -> new ReservationDetails.Event(rs.getString(1), rs.getString(2),
                rs.getString(3), rs.getTimestamp(4).toInstant()), id);
        return new ReservationDetails(findById(id), rows.getFirst(), events);
    }

    public boolean overdue(long productId, LocalDate today) {
        return Boolean.TRUE.equals(jdbcTemplate.queryForObject("""
                SELECT EXISTS (SELECT 1 FROM reservations WHERE product_id=? AND
                    status='IN_USE' AND end_date <= ?)
                """, Boolean.class, productId, today));
    }

    public List<Long> expiredPending(LocalDate today) {
        return jdbcTemplate.queryForList("""
                SELECT id FROM reservations WHERE status='PENDING' AND start_date < ?
                ORDER BY id LIMIT 100 FOR UPDATE SKIP LOCKED
                """, Long.class, today);
    }

    public void changeStatus(long reservationId, String status) {
        jdbcTemplate.update("UPDATE reservations SET status = ?, updated_at = now() WHERE id = ?",
                status, reservationId);
    }

    public record RentalProduct(long id, long ownerId, BigDecimal dailyPrice,
                                String city, String district, String addressLine) {
    }
}
