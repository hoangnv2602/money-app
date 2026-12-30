import 'package:equatable/equatable.dart';

/// Khớp với WalletType của API: 1=Cash, 2=Bank, 3=EWallet, 4=Savings.
enum WalletType { cash, bank, eWallet, savings }

extension WalletTypeExtension on WalletType {
  String get displayName => switch (this) {
        WalletType.cash => 'Tiền mặt',
        WalletType.bank => 'Tài khoản ngân hàng',
        WalletType.eWallet => 'Ví điện tử',
        WalletType.savings => 'Ví tiết kiệm',
      };

  int get apiValue => switch (this) {
        WalletType.cash => 1,
        WalletType.bank => 2,
        WalletType.eWallet => 3,
        WalletType.savings => 4,
      };

  static WalletType fromValue(int value) => switch (value) {
        2 => WalletType.bank,
        3 => WalletType.eWallet,
        4 => WalletType.savings,
        _ => WalletType.cash,
      };
}

class Wallet extends Equatable {
  final String id;
  final String customerId;
  final String name;

  /// Số dư hiện tại do server tính: số dư ban đầu + tổng phát sinh giao dịch.
  final double balance;

  /// Số tiền đã có trong ví lúc tạo.
  final double initialBalance;

  final String currency;
  final String color;
  final int walletType;
  final String? bankName;

  /// Ghi chú tự do của người dùng, ví dụ mục đích dùng ví. Rỗng thì coi như chưa có.
  final String? note;
  final bool isDefault;
  final bool isActive;
  final bool excludeFromTotal;
  final DateTime? createdAt;

  /// Số tiền mục tiêu nếu ví này đang được dùng làm mục tiêu tiết kiệm; null = ví
  /// thường. Không có entity Goal riêng — một ví tiết kiệm CHÍNH LÀ một mục tiêu.
  final double? targetAmount;

  /// Hạn hoàn thành; null = không đặt hạn.
  final DateTime? targetDate;

  /// Quyền của mình trên ví người khác chia sẻ: 1 = chỉ xem, 2 = được ghi giao dịch.
  /// Null = ví của mình.
  final int? sharePermission;

  /// Tên chủ ví; null khi là ví của mình.
  final String? ownerName;

  const Wallet({
    required this.id,
    required this.customerId,
    required this.name,
    required this.balance,
    this.initialBalance = 0,
    this.currency = 'VND',
    this.color = '#2563EB',
    this.walletType = 1,
    this.bankName,
    this.note,
    this.isDefault = false,
    this.isActive = true,
    this.excludeFromTotal = false,
    this.createdAt,
    this.targetAmount,
    this.targetDate,
    this.sharePermission,
    this.ownerName,
  });

  /// Ví của người khác, mình được cho xem chung.
  bool get isShared => sharePermission != null;

  /// Ghi giao dịch vào ví này được không.
  bool get canWrite => sharePermission != 1;

  bool get isGoal => targetAmount != null && targetAmount! > 0;

  /// Chỉ dùng để thay số dư bằng số tính tại máy — các trường khác giữ nguyên.
  Wallet copyWith({double? balance}) => Wallet(
        id: id,
        customerId: customerId,
        name: name,
        balance: balance ?? this.balance,
        initialBalance: initialBalance,
        currency: currency,
        color: color,
        walletType: walletType,
        bankName: bankName,
        note: note,
        isDefault: isDefault,
        isActive: isActive,
        excludeFromTotal: excludeFromTotal,
        createdAt: createdAt,
        targetAmount: targetAmount,
        targetDate: targetDate,
        sharePermission: sharePermission,
        ownerName: ownerName,
      );

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      name: json['name'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      initialBalance: (json['initialBalance'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'VND',
      color: json['color'] as String? ?? '#2563EB',
      walletType: json['walletType'] as int? ?? 1,
      bankName: json['bankName'] as String?,
      note: json['note'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      excludeFromTotal: json['excludeFromTotal'] as bool? ?? false,
      // Trường không bắt buộc: thiếu thì để null thay vì làm hỏng cả danh sách ví.
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      targetAmount: (json['targetAmount'] as num?)?.toDouble(),
      targetDate: json['targetDate'] != null
          ? DateTime.parse(json['targetDate'] as String)
          : null,
      sharePermission: json['sharePermission'] as int?,
      ownerName: json['ownerName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'currency': currency,
      'color': color,
      'walletType': walletType,
      'bankName': bankName,
      'note': note,
      'initialBalance': initialBalance,
      'isDefault': isDefault,
      'excludeFromTotal': excludeFromTotal,
      if (targetAmount != null) 'targetAmount': targetAmount,
      if (targetDate != null) 'targetDate': targetDate!.toUtc().toIso8601String(),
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
        initialBalance,
        walletType,
        bankName,
        note,
        isDefault,
        isActive,
        excludeFromTotal,
        createdAt,
        targetAmount,
        targetDate,
        sharePermission,
        ownerName,
      ];
}