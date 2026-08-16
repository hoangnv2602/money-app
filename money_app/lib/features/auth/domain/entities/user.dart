import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final bool isPremium;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.isPremium = false,
  });

  /// API trả về 'fullName'; giữ 'name' làm phương án dự phòng cho dữ liệu cache cũ.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: (json['fullName'] ?? json['name'] ?? '') as String,
      isPremium: json['isPremium'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, email, name, isPremium];
}
