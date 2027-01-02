import '../../../../core/utils/calendar_date.dart';
/// Trùng với `CreateWalletRequest` bên api/src/DDD.Application.Contracts/Wallets/.
///
/// Mọi mốc thời gian gửi lên API đều phải là UTC — chuẩn hoá ngay trong `toJson` chứ
/// không tin chỗ gọi, xem `create_transfer_request.dart` cho lý do đầy đủ.
class CreateWalletRequest {
  /// Id do client sinh để tạo được ví lúc không có mạng. Gửi lại cùng id thì server
  /// trả về chính ví đó thay vì tạo thêm bản ghi thứ hai.
  final String? id;

  final String name;
  final String currency;
  final String color;
  final String? icon;
  final int walletType;
  final String? bankName;
  final String? note;
  final double initialBalance;
  final bool isDefault;
  final bool excludeFromTotal;

  /// Bỏ trống hoặc <= 0 nghĩa là ví thường, không theo dõi tiến độ mục tiêu.
  final double? targetAmount;
  final DateTime? targetDate;

  /// Ba trường của thẻ tín dụng; hạn mức là bắt buộc với loại ví đó.
  final double? creditLimit;
  final int? statementDay;
  final int? paymentDueDay;

  const CreateWalletRequest({
    this.id,
    required this.name,
    required this.walletType,
    this.currency = 'VND',
    this.color = '#2563EB',
    this.icon,
    this.bankName,
    this.note,
    this.initialBalance = 0,
    this.isDefault = false,
    this.excludeFromTotal = false,
    this.targetAmount,
    this.targetDate,
    this.creditLimit,
    this.statementDay,
    this.paymentDueDay,
  });

  CreateWalletRequest withId(String id) => CreateWalletRequest(
        id: id,
        name: name,
        walletType: walletType,
        currency: currency,
        color: color,
        icon: icon,
        bankName: bankName,
        note: note,
        initialBalance: initialBalance,
        isDefault: isDefault,
        excludeFromTotal: excludeFromTotal,
        targetAmount: targetAmount,
        targetDate: targetDate,
        creditLimit: creditLimit,
        statementDay: statementDay,
        paymentDueDay: paymentDueDay,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'currency': currency,
        'color': color,
        if (icon != null) 'icon': icon,
        'walletType': walletType,
        if (bankName != null) 'bankName': bankName,
        if (note != null) 'note': note,
        'initialBalance': initialBalance,
        'isDefault': isDefault,
        'excludeFromTotal': excludeFromTotal,
        if (targetAmount != null) 'targetAmount': targetAmount,
        if (targetDate != null) 'targetDate': CalendarDate.toWire(targetDate!),
        if (creditLimit != null) 'creditLimit': creditLimit,
        if (statementDay != null) 'statementDay': statementDay,
        if (paymentDueDay != null) 'paymentDueDay': paymentDueDay,
      };
}
