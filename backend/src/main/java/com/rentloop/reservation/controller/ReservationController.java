package com.rentloop.reservation.controller;

import com.rentloop.reservation.dto.CreateReservationRequest;
import com.rentloop.reservation.dto.ReservationResponse;
import com.rentloop.reservation.service.ReservationService;
import com.rentloop.reservation.dto.ReservationDetails;
import com.rentloop.reservation.dto.ReservationDetails.Reason;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class ReservationController {
    private final ReservationService reservationService;

    public ReservationController(ReservationService reservationService) {
        this.reservationService = reservationService;
    }

    @PostMapping("/reservations")
    public ResponseEntity<ReservationResponse> create(
            @Valid @RequestBody CreateReservationRequest request,
            Authentication authentication) {
        ReservationResponse created = reservationService.create(
                Long.parseLong(authentication.getName()), request);
        return ResponseEntity.created(URI.create("/api/v1/reservations/" + created.id()))
                .body(created);
    }

    @GetMapping("/me/reservations")
    public List<ReservationResponse> myReservations(Authentication authentication) {
        return reservationService.forRenter(Long.parseLong(authentication.getName()));
    }

    @GetMapping("/owner/reservations")
    public List<ReservationResponse> ownerReservations(Authentication authentication) {
        return reservationService.forOwner(Long.parseLong(authentication.getName()));
    }

    @PostMapping("/reservations/{reservationId}/approve")
    public ReservationResponse approve(@PathVariable long reservationId,
                                       Authentication authentication) {
        return reservationService.decide(Long.parseLong(authentication.getName()), reservationId, true, null);
    }

    @PostMapping("/reservations/{reservationId}/reject")
    public ReservationResponse reject(@PathVariable long reservationId,
                                      Authentication authentication,
                                      @Valid @RequestBody(required = false) Reason input) {
        return reservationService.decide(Long.parseLong(authentication.getName()), reservationId,
                false, input == null ? "İlan sahibi talebi reddetti." : input.reason());
    }

    @GetMapping("/reservations/{id}")
    public ReservationDetails details(@PathVariable long id, Authentication authentication) {
        return reservationService.details(Long.parseLong(authentication.getName()), id);
    }

    @PostMapping("/reservations/{id}/cancel")
    public ReservationResponse cancel(@PathVariable long id, @Valid @RequestBody Reason input,
                                      Authentication authentication) {
        return reservationService.cancel(Long.parseLong(authentication.getName()), id, input.reason());
    }
}
