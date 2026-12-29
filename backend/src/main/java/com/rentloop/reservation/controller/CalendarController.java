package com.rentloop.reservation.controller;

import com.rentloop.reservation.dto.CalendarDtos.*;
import com.rentloop.reservation.service.CalendarService;
import jakarta.validation.Valid;
import java.time.LocalDate;
import java.util.List;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1")
public class CalendarController {
    private final CalendarService service;
    public CalendarController(CalendarService service) { this.service = service; }

    @GetMapping("/products/{product}/availability")
    public Availability availability(@PathVariable long product,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        return service.availability(product, startDate, endDate);
    }

    @GetMapping("/owner/products/{product}/blocks")
    public List<Block> list(@PathVariable long product, Authentication auth) {
        return service.list(Long.parseLong(auth.getName()), product);
    }

    @PostMapping("/owner/products/{product}/blocks")
    @ResponseStatus(HttpStatus.CREATED)
    public Block create(@PathVariable long product, Authentication auth,
                        @Valid @RequestBody BlockInput input) {
        return service.create(Long.parseLong(auth.getName()), product, input);
    }

    @DeleteMapping("/owner/products/{product}/blocks/{block}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void remove(@PathVariable long product, @PathVariable long block, Authentication auth) {
        service.remove(Long.parseLong(auth.getName()), product, block);
    }
}
