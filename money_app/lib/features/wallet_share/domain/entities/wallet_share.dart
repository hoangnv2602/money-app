import 'package:equatable/equatable.dart';

/// Khớp với WalletSharePermission của API.
enum WalletSharePermission {
  view(1),
  write(2);

  final int value;

  const WalletSharePermission(this.value);

  static WalletSharePermission fromValue(int? value) =>
      value == write.value ? write : view;
}

/// Một người trong danh sách chia sẻ, nhìn từ phía chủ ví.
class WalletShare extends Equatable {
  final String id;
  final String email;

  /// Chỉ có sau khi người đó đồng ý.
  final String? name;
  final WalletSharePermission permission;
  final bool isAccepted;

  const WalletShare({
    required this.id,
    required this.email,
    this.name,
    required this.permission,
    required this.isAccepted,
  });

  factory WalletShare.fromJson(Map<String, dynamic> json) => WalletShare(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String?,
        permission: WalletSharePermission.fromValue(json['permission'] as int?),
        isAccepted: json['isAccepted'] as bool? ?? false,
      );

  String get displayName => (name?.trim().isNotEmpty ?? false) ? name!.trim() : email;

  @override
  List<Object?> get props => [id, email, name, permission, isAccepted];
}
