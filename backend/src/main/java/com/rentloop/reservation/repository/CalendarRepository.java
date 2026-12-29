package com.rentloop.reservation.repository;

import com.rentloop.reservation.dto.CalendarDtos.*;
import java.time.LocalDate;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class CalendarRepository {
    private final JdbcTemplate db;
    public CalendarRepository(JdbcTemplate db) { this.db = db; }

    public boolean owned(long uid, long product, boolean lock) {
        return !db.queryForList("""
                SELECT id FROM products WHERE owner_id=? AND id=? AND status='ACTIVE'
                """ + (lock ? " FOR UPDATE" : ""), Long.class, uid, product).isEmpty();
    }

    public boolean published(long product) {
        return Boolean.TRUE.equals(db.queryForObject("""
                SELECT EXISTS (SELECT 1 FROM products p JOIN addresses a ON a.id=p.address_id
                    WHERE p.id=? AND p.status='ACTIVE' AND a.active)
                """, Boolean.class, product));
    }

    public List<Block> blocks(long product) {
        return db.query("""
                SELECT id,start_date,end_date,reason FROM availability_blocks
                WHERE product_id=? ORDER BY start_date,id
                """, (rs, n) -> new Block(rs.getLong(1), rs.getDate(2).toLocalDate(),
                        rs.getDate(3).toLocalDate(), rs.getString(4)), product);
    }

    public List<Range> ranges(long product, LocalDate start, LocalDate end) {
        return db.query("""
                SELECT start_date,end_date FROM availability_blocks
                  WHERE product_id=? AND start_date < ? AND end_date > ?
                UNION ALL
                SELECT start_date,end_date FROM reservations
                  WHERE product_id=? AND status IN ('APPROVED','IN_USE')
                    AND start_date < ? AND end_date > ?
                ORDER BY start_date,end_date
                """, (rs,n) -> new Range(rs.getDate(1).toLocalDate(),rs.getDate(2).toLocalDate()),
                product,end,start,product,end,start);
    }

    public Block insert(long product, BlockInput input) {
        String reason = input.reason() == null ? null : input.reason().strip();
        Long id = db.queryForObject("""
                INSERT INTO availability_blocks(product_id,start_date,end_date,reason)
                VALUES (?,?,?,?) RETURNING id
                """, Long.class, product, input.startDate(), input.endDate(), reason);
        return new Block(id, input.startDate(), input.endDate(), reason);
    }

    public int delete(long product, long block) {
        return db.update("DELETE FROM availability_blocks WHERE product_id=? AND id=?", product, block);
    }
}
