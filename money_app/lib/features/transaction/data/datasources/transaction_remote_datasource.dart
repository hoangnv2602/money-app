import '../../../../core/network/api_service.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_totals.dart';

/// Abstract interface for transaction remote data source
abstract class TransactionRemoteDataSource {
  /// Sổ giao dịch, mới nhất trước. walletId null = gộp mọi ví.
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  });

  /// Tổng thu/chi của phạm vi đang xem, do server tính trên toàn bộ dữ liệu chứ không
  /// chỉ trang hiện tại. Bỏ trống ngày = toàn bộ lịch sử.
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<Transaction> getTransaction(String id);

  Future<Transaction> createTransaction({
    required String walletId,
    required String categoryId,
    required String description,
    required double amount,
    required int transactionType,
    required DateTime transactionDate,
    String? note,
  });

  /// Chuyển tiền giữa hai ví: server ghi hai vế đối ứng trong một lần gọi.
  Future<void> createTransfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    double? receivedAmount,
    required DateTime transactionDate,
    String? description,
    String? note,
  });

  Future<Transaction> updateTransaction(String id, Map<String, dynamic> data);
  Future<void> deleteTransaction(String id);
}

/// Implementation using ApiService
class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final ApiService _apiService;

  TransactionRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async {
    final query = <String, dynamic>{'page': page, 'pageSize': pageSize};

    if (walletId != null) query['walletId'] = walletId;
    if (startDate != null && endDate != null) {
      query['startDate'] = startDate.toUtc().toIso8601String();
      query['endDate'] = endDate.toUtc().toIso8601String();
    }

    final response = await _apiService.get('/transactions', queryParameters: query);

    // Endpoint này trả về envelope phân trang: ApiService đã bóc 'data' ra thành mảng.
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final query = <String, dynamic>{};
    if (walletId != null) query['walletId'] = walletId;
    if (startDate != null) query['startDate'] = startDate.toUtc().toIso8601String();
    if (endDate != null) query['endDate'] = endDate.toUtc().toIso8601String();

    final response = await _apiService.get(
      '/transactions/totals',
      queryParameters: query.isEmpty ? null : query,
    );

    final data = response.data as Map<String, dynamic>;
    return TransactionTotals(
      income: (data['totalIncome'] as num?)?.toDouble() ?? 0,
      expense: (data['totalExpense'] as num?)?.toDouble() ?? 0,
      currency: data['currency'] as String? ?? 'VND',
      count: data['transactionCount'] as int? ?? 0,
    );
  }

  @override
  Future<Transaction> getTransaction(String id) async {
    final response = await _apiService.get('/transactions/$id');
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Transaction> createTransaction({
    required String walletId,
    required String categoryId,
    required String description,
    required double amount,
    required int transactionType,
    required DateTime transactionDate,
    String? note,
  }) async {
    final response = await _apiService.post(
      '/transactions',
      data: {
        'walletId': walletId,
        'categoryId': categoryId,
        'description': description,
        'amount': amount,
        'transactionType': transactionType,
        'transactionDate': transactionDate.toUtc().toIso8601String(),
        'note': note,
      },
    );
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> createTransfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    double? receivedAmount,
    required DateTime transactionDate,
    String? description,
    String? note,
  }) async {
    await _apiService.post(
      '/transactions/transfer',
      data: {
        'fromWalletId': fromWalletId,
        'toWalletId': toWalletId,
        'amount': amount,
        'receivedAmount': receivedAmount,
        'transactionDate': transactionDate.toUtc().toIso8601String(),
        'description': description,
        'note': note,
      },
    );
  }

  @override
  Future<Transaction> updateTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _apiService.put('/transactions/$id', data: data);
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _apiService.delete('/transactions/$id');
  }
}