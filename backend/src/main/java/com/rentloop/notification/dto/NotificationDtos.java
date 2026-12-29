package com.rentloop.notification.dto;

import java.time.Instant;
import java.util.List;

public final class NotificationDtos {
    private NotificationDtos() {}
    public record Notice(long id, Long reservationId, String type, String title, String body,
                         Instant readAt, Instant createdAt) {}
    public record Page(List<Notice> items, int page, int size, long totalElements,
                       int totalPages, long unreadCount) {}
}
