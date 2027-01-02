import 'package:equatable/equatable.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/locale/app_text.dart';

/// Khớp với WalletType của API: 1=Cash, 2=Bank, 3=EWallet, 4=Savings, 5=Credit.
enum WalletType { cash, bank, eWallet, savings, credit }

extension WalletTypeExtension on WalletType {
  String get displayName => switch (this) {
        WalletType.cash => appText.walletTypeCash,
        WalletType.bank => appText.walletTypeBankLabel,
        WalletType.eWallet => appText.walletTypeEWallet,
        WalletType.savings => appText.walletTypeSavingsLabel,
        WalletType.credit => appText.walletTypeCredit,
      };

  int get apiValue => switch (this) {
        WalletType.cash => 1,
        WalletType.bank => 2,
        WalletType.eWallet => 3,
        WalletType.savings => 4,
        WalletType.credit => 5,
      };

  static WalletType fromValue(int value) => switch (value) {
        2 => WalletType.bank,
        3 => WalletType.eWallet,
        4 => WalletType.savings,
        5 => WalletType.credit,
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

  /// Tên hình người dùng chọn; null = chưa chọn, hiện theo tên và loại ví (`walletLook`).
  final String? icon;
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

  /// Hạn mức, chỉ có ở thẻ tín dụng. Số đang nợ là phần âm của [balance].
  final double? creditLimit;

  /// Ngày trong tháng (1-31) chốt sao kê và ngày phải trả nợ.
  final int? statementDay;
  final int? paymentDueDay;

  /// Thứ tự người dùng tự xếp; null = chưa xếp, đứng sau các ví đã xếp.
  final int? sortOrder;

  /// Danh mục không dùng ở ví này. Lưu phần bị tắt để danh mục tạo sau tự có mặt ở mọi ví.
  final List<String> hiddenCategoryIds;

  const Wallet({
    required this.id,
    required this.customerId,
    required this.name,
    required this.balance,
    this.initialBalance = 0,
    this.currency = 'VND',
    this.color = '#2563EB',
    this.icon,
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
    this.creditLimit,
    this.statementDay,
    this.paymentDueDay,
    this.sortOrder,
    this.hiddenCategoryIds = const [],
  });

  /// Ví của người khác, mình được cho xem chung.
  bool get isShared => sharePermission != null;

  /// Ghi giao dịch vào ví này được không.
  bool get canWrite => sharePermission != 1;

  bool get isGoal => targetAmount != null && targetAmount! > 0;

  bool get isCredit => walletType == WalletType.credit.apiValue;

  /// Đang nợ thẻ bao nhiêu; trả dư thì là 0.
  double get owed => balance < 0 ? -balance : 0;

  /// Còn quẹt được bao nhiêu; null nếu không phải thẻ tín dụng.
  double? get availableCredit => creditLimit == null ? null : creditLimit! + balance;

  /// Hạn trả gần nhất tính cả hôm nay, cùng quy tắc với `CreditCycle` bên API: ngày 31 ở
  /// tháng ngắn hơn là ngày cuối tháng.
  DateTime? nextDueDate(DateTime now) {
    final day = paymentDueDay;
    if (day == null) return null;

    DateTime inMonth(int month) {
      final lastDay = DateTime(now.year, month + 1, 0).day;
      return DateTime(now.year, month, day < lastDay ? day : lastDay);
    }

    final due = inMonth(now.month);
    return due.isBefore(DateTime(now.year, now.month, now.day)) ? inMonth(now.month + 1) : due;
  }

  /// Số ngày tới hạn trả nếu đã tới lúc phải nhắc: còn nợ và hạn trong vòng 5 ngày.
  int? creditDueInDays(DateTime now) {
    final due = nextDueDate(now);
    if (!isCredit || !isActive || owed <= 0 || due == null) return null;

    // Qua UTC để ngày đổi giờ mùa hè không làm hụt mất một ngày.
    final days = DateTime.utc(due.year, due.month, due.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
    return days <= creditNoticeDays ? days : null;
  }

  static const creditNoticeDays = 5;

  /// Chỉ dùng để thay số dư bằng số tính tại máy — các trường khác giữ nguyên.
  Wallet copyWith({double? balance}) => Wallet(
        id: id,
        customerId: customerId,
        name: name,
        balance: balance ?? this.balance,
        initialBalance: initialBalance,
        currency: currency,
        color: color,
        icon: icon,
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
        creditLimit: creditLimit,
        statementDay: statementDay,
        paymentDueDay: paymentDueDay,
        sortOrder: sortOrder,
        hiddenCategoryIds: hiddenCategoryIds,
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
      icon: json['icon'] as String?,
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
          ? CalendarDate.parse(json['targetDate'] as String)
          : null,
      sharePermission: json['sharePermission'] as int?,
      ownerName: json['ownerName'] as String?,
      creditLimit: (json['creditLimit'] as num?)?.toDouble(),
      statementDay: json['statementDay'] as int?,
      paymentDueDay: json['paymentDueDay'] as int?,
      sortOrder: json['sortOrder'] as int?,
      hiddenCategoryIds: (json['hiddenCategoryIds'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'currency': currency,
      'color': color,
      if (icon != null) 'icon': icon,
      'walletType': walletType,
      'bankName': bankName,
      'note': note,
      'initialBalance': initialBalance,
      'isDefault': isDefault,
      'excludeFromTotal': excludeFromTotal,
      if (targetAmount != null) 'targetAmount': targetAmount,
      if (targetDate != null) 'targetDate': CalendarDate.toWire(targetDate!),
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
        icon,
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
        creditLimit,
        statementDay,
        paymentDueDay,
        sortOrder,
        hiddenCategoryIds,
      ];
}