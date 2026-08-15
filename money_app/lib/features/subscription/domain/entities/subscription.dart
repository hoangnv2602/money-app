import 'package:equatable/equatable.dart';

enum SubscriptionPlan { free, pro, premium }

class Subscription extends Equatable {
  final String id;
  final SubscriptionPlan plan;
  final DateTime? expiresAt;
  final bool isActive;

  const Subscription({
    required this.id,
    required this.plan,
    this.expiresAt,
    this.isActive = false,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      plan: SubscriptionPlan.values.firstWhere(
        (e) => e.name == json['plan'],
        orElse: () => SubscriptionPlan.free,
      ),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? false,
    );
  }

  bool get isPro => plan == SubscriptionPlan.pro || plan == SubscriptionPlan.premium;

  @override
  List<Object?> get props => [id, plan, expiresAt, isActive];
}
