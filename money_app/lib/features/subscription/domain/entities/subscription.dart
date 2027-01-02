import 'package:equatable/equatable.dart';

import 'subscription_categories.dart';

/// Gói thuê bao đang dùng, ánh xạ từ SubscriptionDto của API.
/// Không còn enum plan cứng (free/pro/premium): gói do admin tạo trong bảng
/// SubscriptionPlans nên tên gói là dữ liệu, không phải hằng số trong code.
class Subscription extends Equatable {
  final String id;
  final String planId;
  final String planName;

  /// 'App' | 'BankLinking' — sao chép từ gói, xem [SubscriptionCategories].
  final String planCategory;
  final DateTime startDate;
  final DateTime endDate;
  final double amount;
  final String paymentMethod;

  /// 'Active' | 'Expired' | 'Cancelled'
  final String status;

  const Subscription({
    required this.id,
    required this.planId,
    required this.planName,
    this.planCategory = SubscriptionCategories.app,
    required this.startDate,
    required this.endDate,
    required this.amount,
    this.paymentMethod = 'Stripe',
    required this.status,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      planId: json['subscriptionPlanId'] as String,
      planName: json['planName'] as String? ?? '',
      planCategory: json['planCategory'] as String? ?? SubscriptionCategories.app,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['paymentMethod'] as String? ?? 'Stripe',
      status: json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subscriptionPlanId': planId,
        'planName': planName,
        'planCategory': planCategory,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'amount': amount,
        'paymentMethod': paymentMethod,
        'status': status,
      };

  bool get isActive => status == 'Active' && endDate.isAfter(DateTime.now().toUtc());

  /// Google tự gia hạn và chỉ huỷ được ở Google Play.
  bool get isFromGooglePlay => paymentMethod == 'GooglePlay';

  /// Có gói đang chạy nghĩa là đã trả tiền — app dùng cờ này để mở tính năng trả phí.
  bool get isPro => isActive;

  DateTime? get expiresAt => endDate;

  @override
  List<Object?> get props =>
      [id, planId, planName, planCategory, startDate, endDate, amount, status];
}
