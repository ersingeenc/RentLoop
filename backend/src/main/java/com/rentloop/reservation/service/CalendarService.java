package com.rentloop.reservation.service;

import com.rentloop.common.error.AuthException;
import com.rentloop.reservation.dto.CalendarDtos.*;
import com.rentloop.reservation.repository.CalendarRepository;
import com.rentloop.reservation.repository.ReservationRepository;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CalendarService {
    private final CalendarRepository calendar;
    private final ReservationRepository reservations;
    public CalendarService(CalendarRepository calendar, ReservationRepository reservations) {
        this.calendar = calendar;
        this.reservations = reservations;
    }

    @Transactional(readOnly = true)
    public Availability availability(long product, LocalDate start, LocalDate end) {
        long days = ChronoUnit.DAYS.between(start, end);
        if (days < 1 || days > 400) throw invalidDates();
        if (!calendar.published(product)) throw missing();
        return new Availability(calendar.ranges(product, start, end));
    }

    @Transactional(readOnly = true)
    public List<Block> list(long uid, long product) {
        if (!calendar.owned(uid, product, false)) throw missing();
        return calendar.blocks(product);
    }

    @Transactional
    public Block create(long uid, long product, BlockInput input) {
        LocalDate start = input.startDate(), end = input.endDate();
        long days = ChronoUnit.DAYS.between(start, end);
        if (start.isBefore(LocalDate.now(ZoneId.of("Europe/Istanbul"))) || days < 1 || days > 30) {
            throw invalidDates();
        }
        if (!calendar.owned(uid, product, true)) throw missing();
        if (reservations.hasBlockConflict(product, start, end)
                || reservations.hasApprovedConflict(product, start, end)) {
            throw new AuthException(HttpStatus.CONFLICT, "CALENDAR_CONFLICT",
                    "Tarihler kapalı bir dönemle veya onaylı kiralamayla çakışıyor.");
        }
        return calendar.insert(product, input);
    }

    @Transactional
    public void remove(long uid, long product, long block) {
        if (!calendar.owned(uid, product, true) || calendar.delete(product, block) == 0) throw missing();
    }

    private AuthException missing() {
        return new AuthException(HttpStatus.NOT_FOUND, "CALENDAR_NOT_FOUND",
                "İlan veya tarih kaydı bulunamadı.");
    }

    private AuthException invalidDates() {
        return new AuthException(HttpStatus.BAD_REQUEST, "INVALID_DATES", "Tarih aralığını kontrol et.");
    }
}
