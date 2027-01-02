import 'package:equatable/equatable.dart';

import 'subscription_categories.dart';

/// Gói thuê bao do admin cấu hình. App chỉ hiển thị và cho chọn, không hardcode tên gói.
class SubscriptionPlanOption extends Equatable {
  final String id;
  final String name;
  final String? description;

  /// 'Monthly' | 'Yearly'
  final String planType;

  /// 'App' | 'BankLinking' — xem [SubscriptionCategories].
  final String category;

  final double price;
  final double? discountedPrice;
  final int durationDays;
  final int maxDevices;

  /// Mã gói trên Google Play; null là không mua được trong app.
  final String? googlePlayProductId;

  const SubscriptionPlanOption({
    required this.id,
    required this.name,
    this.description,
    required this.planType,
    this.category = SubscriptionCategories.app,
    required this.price,
    this.discountedPrice,
    required this.durationDays,
    this.maxDevices = 5,
    this.googlePlayProductId,
  });

  factory SubscriptionPlanOption.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanOption(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      planType: json['planType'] as String? ?? 'Monthly',
      category: json['category'] as String? ?? SubscriptionCategories.app,
      price: (json['price'] as num).toDouble(),
      discountedPrice: (json['discountedPrice'] as num?)?.toDouble(),
      durationDays: json['durationDays'] as int? ?? 30,
      maxDevices: json['maxDevices'] as int? ?? 5,
      googlePlayProductId: json['googlePlayProductId'] as String?,
    );
  }

  /// Giá thực trả: có giá khuyến mãi thì lấy giá đó.
  double get effectivePrice => discountedPrice ?? price;

  @override
  List<Object?> get props => [
        id,
        name,
        planType,
        category,
        price,
        discountedPrice,
        durationDays,
        maxDevices,
        googlePlayProductId,
      ];
}
