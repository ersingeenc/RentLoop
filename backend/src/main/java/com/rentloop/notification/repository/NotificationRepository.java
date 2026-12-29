package com.rentloop.notification.repository;

import com.rentloop.notification.dto.NotificationDtos.*;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class NotificationRepository {
    private final JdbcTemplate db;
    private static final RowMapper<Notice> MAPPER = (rs, n) -> {
        var read = rs.getTimestamp("read_at");
        return new Notice(rs.getLong("id"), rs.getObject("reservation_id", Long.class),
                rs.getString("type"), rs.getString("title"), rs.getString("body"),
                read == null ? null : read.toInstant(), rs.getTimestamp("created_at").toInstant());
    };

    public NotificationRepository(JdbcTemplate db) { this.db = db; }

    public void insert(long recipient, long reservationId, String type, String title, String body) {
        db.update("""
                INSERT INTO notifications(user_id, reservation_id, type, title, body)
                VALUES (?, ?, ?, ?, ?)
                """, recipient, reservationId, type, title, body);
    }

    public Page page(long uid, boolean unread, int page, int size) {
        long[] counts = db.queryForObject("""
                SELECT count(*), count(*) FILTER (WHERE read_at IS NULL)
                FROM notifications WHERE user_id=?
                """, (rs, n) -> new long[]{rs.getLong(1), rs.getLong(2)}, uid);
        long total = unread ? counts[1] : counts[0];
        List<Notice> items = db.query("""
                SELECT * FROM notifications
                WHERE user_id=? AND (NOT ? OR read_at IS NULL)
                ORDER BY created_at DESC, id DESC LIMIT ? OFFSET ?
                """, MAPPER, uid, unread, size, (long) page * size);
        return new Page(items, page, size, total, (int) ((total + size - 1) / size), counts[1]);
    }

    public Notice mark(long uid, long id) {
        return db.query("""
                UPDATE notifications SET read_at=COALESCE(read_at,now())
                WHERE user_id=? AND id=? RETURNING *
                """, MAPPER, uid, id).stream().findFirst().orElse(null);
    }
}
