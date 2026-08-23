/// Trùng với `UpdateWalletRequest` bên api/src/DDD.Application.Contracts/Wallets/.
///
/// Trường nào null là "không đổi" — nên `toJson` bỏ hẳn khoá đó khỏi payload.
class UpdateWalletRequest {
  final String? name;
  final String? color;
  final String? bankName;

  /// Null là không đổi. Muốn xoá ghi chú thì truyền chuỗi rỗng `''`, không truyền null.
  final String? note;

  final double? initialBalance;
  final bool? isDefault;
  final bool? isActive;
  final bool? excludeFromTotal;

  const UpdateWalletRequest({
    this.name,
    this.color,
    this.bankName,
    this.note,
    this.initialBalance,
    this.isDefault,
    this.isActive,
    this.excludeFromTotal,
  });

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (color != null) 'color': color,
        if (bankName != null) 'bankName': bankName,
        if (note != null) 'note': note,
        if (initialBalance != null) 'initialBalance': initialBalance,
        if (isDefault != null) 'isDefault': isDefault,
        if (isActive != null) 'isActive': isActive,
        if (excludeFromTotal != null) 'excludeFromTotal': excludeFromTotal,
      };
}
