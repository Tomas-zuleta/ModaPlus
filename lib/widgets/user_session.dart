import 'package:modaplus/models/user_role.dart';

class UserSession {
  final String name;
  final String email;
  final String phone;
  final String address;
  final UserRole role;

  const UserSession({
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.address = '',
  });

  UserSession copyWith({
    String? name,
    String? phone,
    String? address,
    String? email,
  }) {
    return UserSession(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role,
    );
  }
}
