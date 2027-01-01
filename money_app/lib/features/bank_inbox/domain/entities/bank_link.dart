import 'package:equatable/equatable.dart';

class BankLink extends Equatable {
  final String walletId;
  final String walletName;
  final DateTime? lastReceivedAt;

  /// Chỉ có ngay sau khi tạo; máy chủ không giữ bản đọc được.
  final String? key;

  const BankLink({
    required this.walletId,
    required this.walletName,
    this.lastReceivedAt,
    this.key,
  });

  factory BankLink.fromJson(Map<String, dynamic> json) => BankLink(
        walletId: json['walletId'] as String,
        walletName: json['walletName'] as String? ?? '',
        lastReceivedAt: json['lastReceivedAt'] == null
            ? null
            : DateTime.parse(json['lastReceivedAt'] as String).toLocal(),
        key: json['key'] as String?,
      );

  @override
  List<Object?> get props => [walletId, walletName, lastReceivedAt, key];
}
