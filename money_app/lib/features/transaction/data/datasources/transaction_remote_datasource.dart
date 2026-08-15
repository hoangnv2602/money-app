import '../../../../core/network/api_service.dart';
import '../../domain/entities/transaction.dart';

/// Abstract interface for transaction remote data source
abstract class TransactionRemoteDataSource {
  Future<List<Transaction>> getTransactions({
    String? bookId,
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<List<Transaction>> getTransactionsByWallet(String walletId);
  Future<Transaction> getTransaction(String id);
  Future<Transaction> createTransaction({
    required String bookId,
    String? walletId,
    required String categoryId,
    required String description,
    required double amount,
    required int transactionType,
    required DateTime transactionDate,
    String? note,
    String? color,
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
    String? bookId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final targetBookId = bookId ?? '1';

    if (startDate != null && endDate != null) {
      final startIso = startDate.toUtc().toIso8601String();
      final endIso = endDate.toUtc().toIso8601String();
      final response = await _apiService.get(
        '/transactions/book/$targetBookId?startDate=$startIso&endDate=$endIso',
      );
      final list = response.data as List<dynamic>;
      return list
          .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    final response = await _apiService.get('/transactions/book/$targetBookId');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Transaction>> getTransactionsByWallet(String walletId) async {
    final response = await _apiService.get('/transactions/wallet/$walletId');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Transaction> getTransaction(String id) async {
    final response = await _apiService.get('/transactions/$id');
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Transaction> createTransaction({
    required String bookId,
    String? walletId,
    required String categoryId,
    required String description,
    required double amount,
    required int transactionType,
    required DateTime transactionDate,
    String? note,
    String? color,
  }) async {
    final response = await _apiService.post(
      '/transactions',
      data: {
        'bookId': bookId,
        'walletId': walletId,
        'categoryId': categoryId,
        'description': description,
        'amount': amount,
        'transactionType': transactionType,
        'transactionDate': transactionDate.toUtc().toIso8601String(),
        'note': note,
        'color': color,
      },
    );
    return Transaction.fromJson(response.data as Map<String, dynamic>);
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