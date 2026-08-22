/// Trùng với `UpdateTransactionRequest` bên
/// api/src/DDD.Application.Contracts/Transactions/.
///
/// Trường nào null là "không đổi".
class UpdateTransactionRequest {
  final String? walletId;
  final String? categoryId;
  final String? description;
  final double? amount;
  final int? transactionType;
  final DateTime? transactionDate;
  final String? note;

  const UpdateTransactionRequest({
    this.walletId,
    this.categoryId,
    this.description,
    this.amount,
    this.transactionType,
    this.transactionDate,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        if (walletId != null) 'walletId': walletId,
        if (categoryId != null) 'categoryId': categoryId,
        if (description != null) 'description': description,
        if (amount != null) 'amount': amount,
        if (transactionType != null) 'transactionType': transactionType,
        if (transactionDate != null)
          'transactionDate': transactionDate!.toIso8601String(),
        if (note != null) 'note': note,
      };
}
