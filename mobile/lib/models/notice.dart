class Notice {
  const Notice(
    this.id,
    this.reservationId,
    this.title,
    this.body,
    this.unread,
    this.created,
  );
  final int id;
  final int? reservationId;
  final String title;
  final String body;
  final bool unread;
  final DateTime created;

  factory Notice.fromJson(Map<String, dynamic> row) => Notice(
    row['id'] as int,
    row['reservationId'] as int?,
    row['title'] as String,
    row['body'] as String,
    row['readAt'] == null,
    DateTime.parse(row['createdAt'] as String).toLocal(),
  );
}

class NoticePage {
  NoticePage.fromJson(Map<String, dynamic> row)
    : items = (row['items'] as List)
          .cast<Map<String, dynamic>>()
          .map(Notice.fromJson)
          .toList(),
      unread = row['unreadCount'] as int,
      pages = row['totalPages'] as int;
  final List<Notice> items;
  final int unread;
  final int pages;
}
