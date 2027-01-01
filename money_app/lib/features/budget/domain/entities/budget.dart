import 'package:equatable/equatable.dart';

import '../../../../core/utils/calendar_date.dart';
import 'budget_period_type.dart';
import '../../../../core/locale/app_text.dart';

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

  /// Các danh mục khác cùng chung hạn mức với [categoryId].
  final List<String> extraCategoryIds;

  /// Ngân sách cho mọi danh mục chưa có ngân sách riêng trong cùng kỳ.
  final bool isRemaining;

  /// Danh mục con → danh mục cha, điền tại máy lúc đọc: cần để không cộng ngân sách con với
  /// ngân sách cha vốn đã gồm nó.
  final Map<String, String> categoryParents;

  /// Các danh mục đã có ngân sách riêng, điền tại máy lúc đọc; chỉ có nghĩa với [isRemaining].
  final Set<String> budgetedElsewhere;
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
    this.extraCategoryIds = const [],
    this.isRemaining = false,
    this.categoryParents = const {},
    this.budgetedElsewhere = const {},
    this.isActive = true,
    required this.createdAt,
    this.projectedFrom,
  });

  /// Mọi danh mục được chọn; rỗng với ngân sách tổng và ngân sách "còn lại".
  Set<String> get categoryIds => {?categoryId, ...extraCategoryIds};

  /// Ngân sách tổng, gồm mọi khoản chi.
  bool get isOverall => categoryId == null && !isRemaining;

  /// Trùng phạm vi thì không được chồng kỳ lên nhau, như `Budget.SharesScopeWith` bên api/.
  bool sharesScopeWith(Budget other) =>
      walletId == other.walletId &&
      currency == other.currency &&
      isRemaining == other.isRemaining &&
      (categoryIds.isEmpty && other.categoryIds.isEmpty ||
          categoryIds.any(other.categoryIds.contains));

  /// Khoản chi ở danh mục này có trừ vào ngân sách không.
  bool includesCategory(String id, {String? parentId}) {
    final ids = isRemaining ? budgetedElsewhere : categoryIds;
    final listed = ids.contains(id) || ids.contains(parentId);
    return isRemaining ? !listed : isOverall || listed;
  }

  /// Thay số đã tiêu bằng số tính tại máy; hai số dẫn xuất theo nó cũng tính lại.
  Budget withSpent(
    double spent, {
    Map<String, String> categoryParents = const {},
    Set<String> budgetedElsewhere = const {},
  }) => _copy(
    spentAmount: spent,
    remainingAmount: amount - spent,
    usagePercent: amount <= 0 ? 0 : (spent / amount * 100),
    categoryParents: categoryParents,
    budgetedElsewhere: budgetedElsewhere,
  );

  Budget edited({String? name, double? amount, bool? isActive, bool? isRecurring}) =>
      _copy(name: name, amount: amount, isActive: isActive, isRecurring: isRecurring);

  /// Kỳ sẽ được sinh tiếp theo, chưa tồn tại thật.
  Budget projectedTo(DateTime start, DateTime end) =>
      _copy(spentAmount: 0, startDate: start, endDate: end, projectedFrom: this);

  Budget _copy({
    String? name,
    double? amount,
    double? spentAmount,
    double? remainingAmount,
    double? usagePercent,
    DateTime? startDate,
    DateTime? endDate,
    bool? isRecurring,
    bool? isActive,
    Map<String, String>? categoryParents,
    Set<String>? budgetedElsewhere,
    Budget? projectedFrom,
  }) => Budget(
    id: id,
    walletId: walletId,
    walletName: walletName,
    name: name ?? this.name,
    currency: currency,
    amount: amount ?? this.amount,
    spentAmount: spentAmount ?? this.spentAmount,
    remainingAmount: remainingAmount ?? this.remainingAmount,
    usagePercent: usagePercent ?? this.usagePercent,
    periodType: periodType,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    isRecurring: isRecurring ?? this.isRecurring,
    categoryId: categoryId,
    categoryName: categoryName,
    extraCategoryIds: extraCategoryIds,
    isRemaining: isRemaining,
    categoryParents: categoryParents ?? this.categoryParents,
    budgetedElsewhere: budgetedElsewhere ?? this.budgetedElsewhere,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt,
    projectedFrom: projectedFrom ?? this.projectedFrom,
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
      extraCategoryIds: (json['extraCategoryIds'] as List?)?.cast<String>() ?? const [],
      isRemaining: json['isRemaining'] as bool? ?? false,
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
      'extraCategoryIds': extraCategoryIds,
      'isRemaining': isRemaining,
      'isActive': isActive,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  bool get isProjected => projectedFrom != null;

  /// Đã tiêu quá hạn mức chưa.
  bool get isOverspent => spentAmount > amount;

  /// Ngân sách này áp cho ví nào; null = mọi ví.
  String get scopeLabel => walletName ?? appText.allWalletsScope;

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
    extraCategoryIds,
    isRemaining,
    categoryParents,
    budgetedElsewhere,
    isActive,
    createdAt,
    projectedFrom,
  ];
}
