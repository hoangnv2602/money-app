import 'package:equatable/equatable.dart';

import '../../../../core/utils/calendar_date.dart';
import 'budget_period_type.dart';

class Budget extends Equatable {
  final String id;

  /// Null = ngân sách áp dụng cho mọi ví. Ngân sách thuộc về người dùng, không thuộc ví.
  final String? walletId;
  final String? walletName;

  final String name;

  /// Loại tiền của hạn mức; chỉ giao dịch ở ví cùng loại tiền mới được tính vào.
  final String currency;

  final double amount;

  /// Server tính từ giao dịch trong kỳ, client không tự cộng.
  final double spentAmount;

  /// Còn lại; âm nghĩa là đã tiêu quá hạn mức.
  final double remainingAmount;

  /// Phần trăm đã dùng, do server tính.
  final double usagePercent;

  final BudgetPeriodType periodType;
  final DateTime startDate;
  final DateTime endDate;

  /// Hết kỳ này thì server tự tạo kỳ kế tiếp cùng độ dài, cùng hạn mức.
  final bool isRecurring;

  final String? categoryId;
  final String? categoryName;

  /// Danh mục cha của [categoryId]. Điền tại máy lúc đọc, không đi qua API: cần để không
  /// cộng ngân sách con với ngân sách cha vốn đã gồm nó.
  final String? parentCategoryId;
  final bool isActive;
  final DateTime createdAt;

  /// Có giá trị = kỳ này chưa tồn tại, chỉ là dự kiến suy ra từ ngân sách lặp lại đó.
  /// Không bao giờ ghi xuống máy hay gửi lên server.
  final Budget? projectedFrom;

  const Budget({
    required this.id,
    this.walletId,
    this.walletName,
    required this.name,
    this.currency = 'VND',
    required this.amount,
    required this.spentAmount,
    this.remainingAmount = 0,
    this.usagePercent = 0,
    required this.periodType,
    required this.startDate,
    required this.endDate,
    this.isRecurring = false,
    this.categoryId,
    this.categoryName,
    this.parentCategoryId,
    this.isActive = true,
    required this.createdAt,
    this.projectedFrom,
  });

  /// Thay số đã tiêu bằng số tính tại máy; hai số dẫn xuất theo nó cũng tính lại.
  Budget withSpent(double spent, {String? parentCategoryId}) => Budget(
    id: id,
    walletId: walletId,
    walletName: walletName,
    name: name,
    currency: currency,
    amount: amount,
    spentAmount: spent,
    remainingAmount: amount - spent,
    usagePercent: amount <= 0 ? 0 : (spent / amount * 100),
    periodType: periodType,
    startDate: startDate,
    endDate: endDate,
    isRecurring: isRecurring,
    categoryId: categoryId,
    categoryName: categoryName,
    parentCategoryId: parentCategoryId,
    isActive: isActive,
    createdAt: createdAt,
    projectedFrom: projectedFrom,
  );

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      walletId: json['walletId'] as String?,
      walletName: json['walletName'] as String?,
      name: json['name'] as String,
      currency: json['currency'] as String? ?? 'VND',
      amount: (json['amount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num?)?.toDouble() ?? 0,
      remainingAmount:
          (json['remainingAmount'] as num?)?.toDouble() ??
          ((json['amount'] as num).toDouble() -
              ((json['spentAmount'] as num?)?.toDouble() ?? 0)),
      usagePercent: (json['usagePercent'] as num?)?.toDouble() ?? 0,
      periodType: BudgetPeriodType.fromValue(json['periodType'] as int?),
      startDate: CalendarDate.parse(json['startDate'] as String),
      endDate: CalendarDate.parse(json['endDate'] as String),
      isRecurring: json['isRecurring'] as bool? ?? false,
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'walletId': walletId,
      'name': name,
      'amount': amount,
      'spentAmount': spentAmount,
      'periodType': periodType.value,
      'startDate': CalendarDate.toWire(startDate),
      'endDate': CalendarDate.toWire(endDate),
      'isRecurring': isRecurring,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'isActive': isActive,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  bool get isProjected => projectedFrom != null;

  /// Đã tiêu quá hạn mức chưa.
  bool get isOverspent => spentAmount > amount;

  /// Ngân sách này áp cho ví nào; null = mọi ví.
  String get scopeLabel => walletName ?? 'Mọi ví';

  /// Kỳ này có chứa [date] không (StartDate <= date <= EndDate).
  bool coversDate(DateTime date) => overlaps(date, date);

  /// Kỳ này có trùng lấp với [otherStart]..[otherEnd] không — dùng để kiểm trùng ở
  /// client trước khi gửi lên server, giống `FindOverlappingAsync` bên api/.
  ///
  /// So theo ngày lịch: bản ghi đồng bộ từ trước mang mốc 07:00 giờ Việt Nam (00:00 UTC),
  /// so thẳng với 00:00 giờ máy thì ngày đầu kỳ bị coi là nằm ngoài kỳ.
  bool overlaps(DateTime otherStart, DateTime otherEnd) {
    return CalendarDate.daysBetween(startDate, otherEnd) >= 0 &&
        CalendarDate.daysBetween(otherStart, endDate) >= 0;
  }

  @override
  List<Object?> get props => [
    id,
    walletId,
    walletName,
    name,
    currency,
    amount,
    spentAmount,
    remainingAmount,
    usagePercent,
    periodType,
    startDate,
    endDate,
    isRecurring,
    categoryId,
    categoryName,
    parentCategoryId,
    isActive,
    createdAt,
    projectedFrom,
  ];
}
