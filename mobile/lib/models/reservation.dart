class Reservation {
  const Reservation({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.renterId,
    required this.ownerId,
    required this.startDate,
    required this.endDate,
    required this.dailyPrice,
    required this.totalPrice,
    required this.city,
    required this.district,
    required this.status,
  });

  final int id;
  final int productId;
  final String productTitle;
  final int renterId;
  final int ownerId;
  final DateTime startDate;
  final DateTime endDate;
  final double dailyPrice;
  final double totalPrice;
  final String city;
  final String district;
  final String status;

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
    id: (json['id'] as num).toInt(),
    productId: (json['productId'] as num).toInt(),
    productTitle: json['productTitle'] as String? ?? '',
    renterId: (json['renterId'] as num).toInt(),
    ownerId: (json['ownerId'] as num).toInt(),
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    dailyPrice: (json['dailyPrice'] as num).toDouble(),
    totalPrice: (json['totalPrice'] as num).toDouble(),
    city: json['city'] as String? ?? '',
    district: json['district'] as String? ?? '',
    status: json['status'] as String? ?? 'PENDING',
  );
}

class ReservationEvent {
  ReservationEvent.fromJson(Map<String, dynamic> row)
    : status = row['toStatus'] as String,
      reason = row['reason'] as String?,
      date = DateTime.parse(row['createdAt'] as String).toLocal();
  final String status;
  final String? reason;
  final DateTime date;
}

class ReservationDetail {
  ReservationDetail.fromJson(Map<String, dynamic> row)
    : item = Reservation.fromJson(row['reservation'] as Map<String, dynamic>),
      address = row['addressLine'] as String?,
      history = (row['history'] as List)
          .cast<Map<String, dynamic>>()
          .map(ReservationEvent.fromJson)
          .toList();
  final Reservation item;
  final String? address;
  final List<ReservationEvent> history;
}

class ClosedPeriod {
  ClosedPeriod.fromJson(Map<String, dynamic> row)
    : id = row['id'] as int?,
      reason = row['reason'] as String?,
      start = DateTime.parse(row['startDate'] as String),
      end = DateTime.parse(row['endDate'] as String);
  final int? id;
  final String? reason;
  final DateTime start;
  final DateTime end;
  bool overlaps(DateTime from, DateTime until) =>
      start.isBefore(until) && from.isBefore(end);
}

String rentalStatus(String code) => switch (code) {
  'PENDING' => 'Bekliyor',
  'APPROVED' => 'Onaylandı',
  'REJECTED' => 'Reddedildi',
  'CANCELLED' => 'İptal edildi',
  'EXPIRED' => 'Süresi doldu',
  'IN_USE' => 'Kullanımda',
  'RETURNED' => 'İade edildi',
  'COMPLETED' => 'Tamamlandı',
  _ => code,
};

String dateKey(DateTime day) => DateTime.utc(
  day.year,
  day.month,
  day.day,
).toIso8601String().split('T').first;

String shortDate(DateTime day) => dateKey(day).split('-').reversed.join('.');

DateTime istanbulToday() {
  final now = DateTime.now().toUtc().add(const Duration(hours: 3));
  return DateTime(now.year, now.month, now.day);
}

DateTime shiftDate(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

int daysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
