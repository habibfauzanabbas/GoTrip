// GoTrip - lib/data/models/user_model.dart
import '../../core/utils/date_parser.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? photoUrl;
  final String role;
  final String? organizerId;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl,
    required this.role,
    this.organizerId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      role: (json['role'] as String? ?? 'USER').toUpperCase(),
      organizerId: json['organizerId'] as String?,
      createdAt: parseFirestoreDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'role': role,
      if (organizerId != null) 'organizerId': organizerId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
