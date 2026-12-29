package com.rentloop.reservation.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;

public final class CalendarDtos {
    private CalendarDtos() {}
    public record BlockInput(@NotNull LocalDate startDate, @NotNull LocalDate endDate,
                             @Size(max = 255) String reason) {}
    public record Block(long id, LocalDate startDate, LocalDate endDate, String reason) {}
    public record Range(LocalDate startDate, LocalDate endDate) {}
    public record Availability(List<Range> blockedRanges) {}
}
