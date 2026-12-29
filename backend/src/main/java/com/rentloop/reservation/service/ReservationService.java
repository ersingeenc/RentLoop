package com.rentloop.reservation.service;

import com.rentloop.common.error.AuthException;
import com.rentloop.reservation.dto.CreateReservationRequest;
import com.rentloop.reservation.dto.ReservationResponse;
import com.rentloop.reservation.repository.ReservationRepository;
import com.rentloop.reservation.repository.ReservationRepository.RentalProduct;
import com.rentloop.notification.service.NotificationService;
import com.rentloop.reservation.dto.ReservationDetails;
import org.springframework.scheduling.annotation.Scheduled;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ReservationService {
    private static final ZoneId APP_ZONE = ZoneId.of("Europe/Istanbul");
    private final ReservationRepository repository;

    private final NotificationService notifications;

    public ReservationService(ReservationRepository repository, NotificationService notifications) {
        this.repository = repository;
        this.notifications = notifications;
    }

    @Transactional
    public ReservationResponse create(long renterId, CreateReservationRequest request) {
        LocalDate today = LocalDate.now(APP_ZONE);
        long days = ChronoUnit.DAYS.between(request.startDate(), request.endDate());
        if (request.startDate().isBefore(today) || days < 1 || days > 30) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "INVALID_RESERVATION_DATES",
                    "Başlangıç tarihi bugünden önce olamaz; kiralama 1 ile 30 gün arasında olmalı.");
        }
        RentalProduct product = repository.lockActiveProduct(request.productId());
        if (product == null) {
            throw new AuthException(HttpStatus.NOT_FOUND, "PRODUCT_NOT_FOUND",
                    "Ürün bulunamadı veya artık yayında değil.");
        }
        if (product.ownerId() == renterId) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "OWN_PRODUCT_RENTAL",
                    "Kendi ilanını kiralayamazsın.");
        }
        if (repository.hasBlockConflict(product.id(), request.startDate(), request.endDate())
                || repository.hasApprovedConflict(product.id(), request.startDate(), request.endDate())) {
            throw new AuthException(HttpStatus.CONFLICT, "RESERVATION_CONFLICT",
                    "Seçilen tarih aralığı uygun değil.");
        }
        BigDecimal total = product.dailyPrice().multiply(BigDecimal.valueOf(days));
        long reservationId = repository.insertReservation(product.id(), renterId, product.ownerId(),
                request.startDate(), request.endDate(), product.dailyPrice(), total,
                product.city(), product.district(), product.addressLine());
        repository.insertHistory(reservationId, null, "PENDING", renterId, null);
        var created = repository.findById(reservationId);
        notifications.send(created.ownerId(), created);
        return created;
    }

    @Transactional(readOnly = true)
    public List<ReservationResponse> forRenter(long userId) {
        return repository.findForRenter(userId);
    }

    @Transactional(readOnly = true)
    public List<ReservationResponse> forOwner(long userId) {
        return repository.findForOwner(userId);
    }

    @Transactional
    public ReservationResponse decide(long ownerId, long reservationId, boolean approve, String reason) {
        ReservationResponse reservation = repository.lockReservation(reservationId);
        if (reservation == null || reservation.ownerId() != ownerId) {
            throw new AuthException(HttpStatus.NOT_FOUND, "RESERVATION_NOT_FOUND",
                    "Rezervasyon bulunamadı.");
        }
        if (!"PENDING".equals(reservation.status())) {
            throw new AuthException(HttpStatus.CONFLICT, "INVALID_RESERVATION_STATUS",
                    "Yalnız bekleyen talepler karara bağlanabilir.");
        }
        String nextStatus = approve ? "APPROVED" : "REJECTED";
        if (approve) {
            if (reservation.startDate().isBefore(LocalDate.now(APP_ZONE))) {
                throw new AuthException(HttpStatus.CONFLICT, "RESERVATION_EXPIRED",
                        "Başlangıç tarihi geçmiş bir talep onaylanamaz.");
            }
            if (repository.lockActiveProduct(reservation.productId()) == null) {
                throw new AuthException(HttpStatus.CONFLICT, "PRODUCT_UNAVAILABLE",
                        "İlan artık kiralamaya açık değil.");
            }
            if (repository.overdue(reservation.productId(), LocalDate.now(APP_ZONE))
                    || repository.hasBlockConflict(reservation.productId(), reservation.startDate(), reservation.endDate())
                    || repository.hasApprovedConflict(reservation.productId(), reservation.startDate(), reservation.endDate())) {
                throw new AuthException(HttpStatus.CONFLICT, "RESERVATION_CONFLICT",
                        "Bu tarihler dolu veya önceki kiralama henüz iade edilmedi.");
            }
        }
        return transition(reservation, nextStatus, ownerId, approve ? null : reason);
    }

    @Transactional
    public ReservationDetails details(long uid, long id) {
        ReservationDetails details = repository.details(uid, id);
        if (details == null) throw notFound();
        return details;
    }

    @Transactional
    public ReservationResponse cancel(long uid, long id, String reason) {
        ReservationResponse item = repository.lockReservation(id);
        if (item == null || (item.ownerId() != uid && item.renterId() != uid)) throw notFound();
        if (!"PENDING".equals(item.status()) && !"APPROVED".equals(item.status())) {
            throw new AuthException(HttpStatus.CONFLICT, "INVALID_RESERVATION_STATUS",
                    "Yalnız bekleyen veya teslim alınmamış onaylı kiralama iptal edilebilir.");
        }
        return transition(item, "CANCELLED", uid, reason);
    }

    @Scheduled(fixedDelay = 60000)
    @Transactional
    public void expirePending() {
        for (long id : repository.expiredPending(LocalDate.now(APP_ZONE))) {
            transition(repository.findById(id), "EXPIRED", null, "Başlangıç günü geçti.");
        }
    }

    private ReservationResponse transition(ReservationResponse item, String status,
                                           Long actor, String reason) {
        repository.changeStatus(item.id(), status);
        repository.insertHistory(item.id(), item.status(), status, actor,
                reason == null ? null : reason.strip());
        var result = repository.findById(item.id());
        if (actor == null || actor != item.ownerId()) notifications.send(item.ownerId(), result);
        if (actor == null || actor != item.renterId()) notifications.send(item.renterId(), result);
        return result;
    }

    private AuthException notFound() {
        return new AuthException(HttpStatus.NOT_FOUND, "RESERVATION_NOT_FOUND",
                "Kiralama bulunamadı.");
    }
}
