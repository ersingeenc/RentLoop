package com.rentloop.notification.service;

import com.rentloop.common.error.AuthException;
import com.rentloop.notification.dto.NotificationDtos.*;
import com.rentloop.notification.repository.NotificationRepository;
import com.rentloop.reservation.dto.ReservationResponse;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class NotificationService {
    private final NotificationRepository notices;
    public NotificationService(NotificationRepository notices) { this.notices = notices; }

    @Transactional
    public void send(long recipient, ReservationResponse item) {
        String title = switch (item.status()) {
            case "PENDING" -> "Yeni kiralama talebi";
            case "APPROVED" -> "Talebin onaylandı";
            case "REJECTED" -> "Talebin reddedildi";
            case "CANCELLED" -> "Kiralama iptal edildi";
            case "EXPIRED" -> "Talebin süresi doldu";
            default -> throw new IllegalArgumentException("Beklenmeyen kiralama durumu");
        };
        notices.insert(recipient, item.id(), "RENTAL_" + item.status(), title,
                item.productTitle() + " · " + item.startDate() + " – " + item.endDate());
    }

    @Transactional(readOnly = true)
    public Page page(long uid, boolean unread, int page, int size) {
        return notices.page(uid, unread, page, size);
    }

    @Transactional
    public Notice mark(long uid, long id) {
        Notice notice = notices.mark(uid, id);
        if (notice == null) throw new AuthException(HttpStatus.NOT_FOUND,
                "NOTICE_NOT_FOUND", "Bildirim bulunamadı.");
        return notice;
    }
}
