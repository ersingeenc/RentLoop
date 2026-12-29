class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.status,
    this.phone,
    required this.roles,
    required this.permissions,
  });

  final int id;
  final String fullName;
  final String email;
  final String status;
  final String? phone;

  bool can(String permission) => permissions.contains(permission);
  bool get canList => can('OWNER_ACTIVATE') || can('PRODUCT_OWN_WRITE');
  bool get managesCategories =>
      roles.contains('ADMIN') && can('CATEGORY_ADMIN');
  bool get managesUsers =>
      roles.contains('ADMIN') && can('USER_ADMIN') && can('ROLE_ADMIN');
  final List<String> roles;
  final List<String> permissions;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      status: json['status'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>? ?? const []).cast<String>(),
      permissions: (json['permissions'] as List<dynamic>? ?? const [])
          .cast<String>(),
    );
  }
}
