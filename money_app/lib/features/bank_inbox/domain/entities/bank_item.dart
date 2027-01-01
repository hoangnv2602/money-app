import 'package:equatable/equatable.dart';

enum BankItemSource {
  /// Ngân hàng đã liên kết gửi về máy chủ.
  link,

  /// Đọc từ thông báo trên chính máy này.
  notification,
}

/// Một khoản tiền vào/ra ngân hàng báo, chờ người dùng xác nhận mới thành giao dịch. Luôn là VND.
class BankItem extends Equatable {
  final String id;
  final BankItemSource source;
  final String bankName;
  final bool isIncome;
  final double amount;
  final DateTime occurredAt;
  final String content;

  /// Chỉ có ở khoản từ ngân hàng đã liên kết.
  final String? walletId;

  /// Thông báo trên máy nói về cùng khoản này; xử lý khoản này thì bỏ luôn những thông báo đó.
  final List<String> notificationIds;

  const BankItem({
    required this.id,
    required this.source,
    required this.bankName,
    required this.isIncome,
    required this.amount,
    required this.occurredAt,
    this.content = '',
    this.walletId,
    this.notificationIds = const [],
  });

  factory BankItem.fromJson(Map<String, dynamic> json) => BankItem(
        id: json['id'] as String,
        source: BankItemSource.link,
        bankName: json['bankName'] as String? ?? '',
        isIncome: json['isIncome'] as bool? ?? false,
        amount: (json['amount'] as num).toDouble(),
        occurredAt: DateTime.parse(json['occurredAt'] as String).toLocal(),
        content: json['content'] as String? ?? '',
        walletId: json['walletId'] as String?,
      );

  BankItem withNotifications(List<String> ids) => BankItem(
        id: id,
        source: source,
        bankName: bankName,
        isIncome: isIncome,
        amount: amount,
        occurredAt: occurredAt,
        content: content,
        walletId: walletId,
        notificationIds: ids,
      );

  @override
  List<Object?> get props =>
      [id, source, bankName, isIncome, amount, occurredAt, content, walletId, notificationIds];
}
