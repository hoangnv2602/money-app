import 'package:equatable/equatable.dart';

enum WalletType { basic, linked, credit, savings }

extension WalletTypeExtension on WalletType {
  String get displayName {
    switch (this) {
      case WalletType.basic:
        return 'Ví cơ bản';
      case WalletType.linked:
        return 'Ví liên kết';
      case WalletType.credit:
        return 'Ví tín dụng';
      case WalletType.savings:
        return 'Ví tiết kiệm';
    }
  }

  int get apiValue {
    switch (this) {
      case WalletType.basic:
        return 1;
      case WalletType.linked:
        return 2;
      case WalletType.credit:
        return 3;
      case WalletType.savings:
        return 4;
    }
  }
}

class Wallet extends Equatable {
  final String id;
  final String customerId;
  final String name;
  final double balance;
  final String currency;
  final String color;
  final int walletType;
  final String? bankName;
  final double? goalAmount;
  final DateTime? endDate;
  final bool isDefault;
  final bool isActive;
  final bool excludeFromTotal;
  final DateTime createdAt;

  const Wallet({
    required this.id,
    required this.customerId,
    required this.name,
    required this.balance,
    this.currency = 'VND',
    this.color = '#2563EB',
    this.walletType = 1,
    this.bankName,
    this.goalAmount,
    this.endDate,
    this.isDefault = false,
    this.isActive = true,
    this.excludeFromTotal = false,
    required this.createdAt,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      name: json['name'] as String,
      balance: (json['balance'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'VND',
      color: json['color'] as String? ?? '#2563EB',
      walletType: json['walletType'] as int? ?? 1,
      bankName: json['bankName'] as String?,
      goalAmount: (json['goalAmount'] as num?)?.toDouble(),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
      isDefault: json['isDefault'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      excludeFromTotal: json['excludeFromTotal'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'currency': currency,
      'color': color,
      'walletType': walletType,
      'bankName': bankName,
      'goalAmount': goalAmount,
      'endDate': endDate?.toUtc().toIso8601String(),
      'isDefault': isDefault,
      'excludeFromTotal': excludeFromTotal,
    };
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        name,
        balance,
        currency,
        color,
        walletType,
        bankName,
        goalAmount,
        endDate,
        isDefault,
        isActive,
        excludeFromTotal,
        createdAt,
      ];
}