import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final bool isPremium;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? address;
  final DateTime? dateOfBirth;

  /// Bản lưu trong máy từ trước không có trường này: coi như đã xác minh để không giục
  /// nhầm, lần tải hồ sơ kế tiếp sẽ có giá trị thật.
  final bool emailVerified;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.isPremium = false,
    this.phoneNumber,
    this.avatarUrl,
    this.address,
    this.dateOfBirth,
    this.emailVerified = true,
  });

  /// API trả về 'fullName'; giữ 'name' làm phương án dự phòng cho dữ liệu cache cũ.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: (json['fullName'] ?? json['name'] ?? '') as String,
      isPremium: json['isPremium'] as bool? ?? false,
      phoneNumber: json['phoneNumber'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      address: json['address'] as String?,
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'] as String)
          : null,
      emailVerified: json['emailVerified'] as bool? ?? true,
    );
  }

  /// Đúng hình dạng [User.fromJson] đọc vào.
  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'fullName': name,
    'isPremium': isPremium,
    'phoneNumber': phoneNumber,
    'avatarUrl': avatarUrl,
    'address': address,
    'dateOfBirth': dateOfBirth?.toIso8601String(),
    'emailVerified': emailVerified,
  };

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    isPremium,
    phoneNumber,
    avatarUrl,
    address,
    dateOfBirth,
    emailVerified,
  ];
}
