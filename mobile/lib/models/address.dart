class Address {
  const Address(this.id, this.label, this.city, this.district, this.line);
  final int id;
  final String label;
  final String city;
  final String district;
  final String line;

  factory Address.fromJson(Map<String, dynamic> row) => Address(
    row['id'] as int,
    row['label'] as String,
    row['city'] as String,
    row['district'] as String,
    row['addressLine'] as String,
  );

  Map<String, dynamic> toJson() => {
    'label': label,
    'city': city,
    'district': district,
    'addressLine': line,
  };
}
