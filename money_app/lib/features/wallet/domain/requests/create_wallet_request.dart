/// Trùng với `CreateWalletRequest` bên api/src/DDD.Application.Contracts/Wallets/.
class CreateWalletRequest {
  /// Id do client sinh để tạo được ví lúc không có mạng. Gửi lại cùng id thì server
  /// trả về chính ví đó thay vì tạo thêm bản ghi thứ hai.
  final String? id;

  final String name;
  final String currency;
  final String color;
  final int walletType;
  final String? bankName;
  final String? note;
  final double initialBalance;
  final bool isDefault;
  final bool excludeFromTotal;

  const CreateWalletRequest({
    this.id,
    required this.name,
    required this.walletType,
    this.currency = 'VND',
    this.color = '#2563EB',
    this.bankName,
    this.note,
    this.initialBalance = 0,
    this.isDefault = false,
    this.excludeFromTotal = false,
  });

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'currency': currency,
        'color': color,
        'walletType': walletType,
        if (bankName != null) 'bankName': bankName,
        if (note != null) 'note': note,
        'initialBalance': initialBalance,
        'isDefault': isDefault,
        'excludeFromTotal': excludeFromTotal,
      };
}
