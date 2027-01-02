import '../../../../core/utils/calendar_date.dart';
import '../entities/wallet.dart';

/// Trùng với `UpdateWalletRequest` bên api/src/DDD.Application.Contracts/Wallets/.
///
/// Trường nào null là "không đổi" — nên `toJson` bỏ hẳn khoá đó khỏi payload.
class UpdateWalletRequest {
  final String? name;
  final String? color;
  final String? icon;
  final String? bankName;

  /// Null là không đổi. Muốn xoá ghi chú thì truyền chuỗi rỗng `''`, không truyền null.
  final String? note;

  final double? initialBalance;
  final bool? isDefault;
  final bool? isActive;
  final bool? excludeFromTotal;

  /// Null là không đổi. Muốn bỏ mục tiêu (ví quay lại là ví thường) thì truyền `0` —
  /// một mục tiêu thật luôn phải lớn hơn 0 nên không phải giá trị hợp lệ nào khác, dùng
  /// được làm giá trị "xoá" giống cách `''` xoá ghi chú.
  final double? targetAmount;

  /// Null là không đổi. Muốn bỏ hạn (không đặt hạn nữa) thì truyền
  /// `DateTime.utc(1, 1, 1)` — khớp đúng `DateTime.MinValue` bên api/ dùng làm giá trị
  /// "xoá". Phải dựng thẳng bằng `DateTime.utc(...)`, không phải `DateTime(1).toUtc()`:
  /// đi qua giờ địa phương rồi mới quy đổi có thể lùi ngày xuống dưới năm 1, giá trị mà
  /// .NET không biểu diễn được và ném lỗi phân tích cú pháp.
  final DateTime? targetDate;

  final double? creditLimit;

  /// Null là không đổi, `0` là bỏ.
  final int? statementDay;
  final int? paymentDueDay;

  final int? sortOrder;

  /// Thay cả danh sách. Null là không đổi, rỗng là dùng lại mọi danh mục.
  final List<String>? hiddenCategoryIds;

  /// Giá trị "xoá hạn" cho [targetDate] — xem doc của trường đó.
  static final DateTime clearTargetDate = DateTime.utc(1, 1, 1);

  const UpdateWalletRequest({
    this.name,
    this.color,
    this.icon,
    this.bankName,
    this.note,
    this.initialBalance,
    this.isDefault,
    this.isActive,
    this.excludeFromTotal,
    this.targetAmount,
    this.targetDate,
    this.creditLimit,
    this.statementDay,
    this.paymentDueDay,
    this.sortOrder,
    this.hiddenCategoryIds,
  });

  /// Ví sau khi sửa, theo đúng cách `WalletService.UpdateAsync` bên api/ hiểu các giá trị "xoá".
  Wallet applyTo(Wallet wallet) => Wallet(
        id: wallet.id,
        customerId: wallet.customerId,
        name: name ?? wallet.name,
        balance: wallet.balance,
        initialBalance: initialBalance ?? wallet.initialBalance,
        currency: wallet.currency,
        color: color ?? wallet.color,
        icon: icon ?? wallet.icon,
        walletType: wallet.walletType,
        bankName: bankName ?? wallet.bankName,
        note: note ?? wallet.note,
        isDefault: (isActive ?? wallet.isActive) && (isDefault ?? wallet.isDefault),
        isActive: isActive ?? wallet.isActive,
        excludeFromTotal: excludeFromTotal ?? wallet.excludeFromTotal,
        createdAt: wallet.createdAt,
        targetAmount: targetAmount == 0 ? null : targetAmount ?? wallet.targetAmount,
        targetDate: targetDate == clearTargetDate ? null : targetDate ?? wallet.targetDate,
        sharePermission: wallet.sharePermission,
        ownerName: wallet.ownerName,
        creditLimit: creditLimit ?? wallet.creditLimit,
        statementDay: statementDay == 0 ? null : statementDay ?? wallet.statementDay,
        paymentDueDay: paymentDueDay == 0 ? null : paymentDueDay ?? wallet.paymentDueDay,
        sortOrder: sortOrder ?? wallet.sortOrder,
        hiddenCategoryIds: hiddenCategoryIds ?? wallet.hiddenCategoryIds,
      );

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (color != null) 'color': color,
        if (icon != null) 'icon': icon,
        if (bankName != null) 'bankName': bankName,
        if (note != null) 'note': note,
        if (initialBalance != null) 'initialBalance': initialBalance,
        if (isDefault != null) 'isDefault': isDefault,
        if (isActive != null) 'isActive': isActive,
        if (excludeFromTotal != null) 'excludeFromTotal': excludeFromTotal,
        if (targetAmount != null) 'targetAmount': targetAmount,
        if (targetDate != null) 'targetDate': CalendarDate.toWire(targetDate!),
        if (creditLimit != null) 'creditLimit': creditLimit,
        if (statementDay != null) 'statementDay': statementDay,
        if (paymentDueDay != null) 'paymentDueDay': paymentDueDay,
        if (sortOrder != null) 'sortOrder': sortOrder,
        if (hiddenCategoryIds != null) 'hiddenCategoryIds': hiddenCategoryIds,
      };
}
