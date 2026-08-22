/// Trùng với `CreateBudgetRequest` bên api/src/DDD.Application.Contracts/Budgets/.
class CreateBudgetRequest {
  /// Id do client sinh để tạo được ngân sách lúc không có mạng.
  final String? id;

  /// Bỏ trống = ngân sách áp dụng cho mọi ví.
  final String? walletId;

  final String name;

  /// Bỏ trống = lấy theo ví được bó, hoặc ví mặc định của người dùng.
  final String? currency;

  final double amount;
  final int month;
  final int year;

  /// Bỏ trống = ngân sách tổng, không bó theo danh mục.
  final String? categoryId;

  const CreateBudgetRequest({
    this.id,
    this.walletId,
    required this.name,
    this.currency,
    required this.amount,
    required this.month,
    required this.year,
    this.categoryId,
  });

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (walletId != null) 'walletId': walletId,
        'name': name,
        if (currency != null) 'currency': currency,
        'amount': amount,
        'month': month,
        'year': year,
        if (categoryId != null) 'categoryId': categoryId,
      };
}
