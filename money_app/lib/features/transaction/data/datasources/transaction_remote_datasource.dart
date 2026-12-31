import '../../../../core/network/api_service.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/requests/create_transaction_request.dart';
import '../../domain/requests/create_transfer_request.dart';
import '../../domain/requests/update_transaction_request.dart';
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

  Future<Transaction> createTransaction(CreateTransactionRequest request);

  /// Chuyển tiền giữa hai ví: server ghi hai vế đối ứng trong một lần gọi.
  /// Trả về **hai vế** server vừa ghi, để chỗ gọi lưu xuống máy — không thì màn hình
  /// phải chờ lượt đồng bộ sau mới thấy khoản vừa chuyển.
  Future<List<Transaction>> createTransfer(CreateTransferRequest request);

  Future<Transaction> updateTransaction(String id, UpdateTransactionRequest request);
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

    // Gửi từng mốc độc lập. Trước đây chỉ gửi khi có **cả hai**, mà kỳ "Tương lai" cố ý
    // để endDate null ("từ bây giờ trở đi") — nên không mốc nào được gửi và API trả về
    // 50 giao dịch mới nhất của mọi thời điểm, tức là tab Tương lai đầy giao dịch cũ.
    if (startDate != null) {
      query['startDate'] = startDate.toUtc().toIso8601String();
    }
    if (endDate != null) {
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
      transferIn: (data['totalTransferIn'] as num?)?.toDouble() ?? 0,
      transferOut: (data['totalTransferOut'] as num?)?.toDouble() ?? 0,
      adjustmentIncrease: (data['totalAdjustmentIncrease'] as num?)?.toDouble() ?? 0,
      adjustmentDecrease: (data['totalAdjustmentDecrease'] as num?)?.toDouble() ?? 0,
      excludedIncome: (data['totalExcludedIncome'] as num?)?.toDouble() ?? 0,
      excludedExpense: (data['totalExcludedExpense'] as num?)?.toDouble() ?? 0,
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
  Future<Transaction> createTransaction(CreateTransactionRequest request) async {
    final response =
        await _apiService.post('/transactions', data: request.toJson());
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) async {
    final response =
        await _apiService.post('/transactions/transfer', data: request.toJson());

    // { transferGroupId, outgoing, incoming }
    final data = response.data as Map<String, dynamic>;
    return [
      Transaction.fromJson(data['outgoing'] as Map<String, dynamic>),
      Transaction.fromJson(data['incoming'] as Map<String, dynamic>),
    ];
  }

  @override
  Future<Transaction> updateTransaction(
    String id,
    UpdateTransactionRequest request,
  ) async {
    final response = await _apiService.put('/transactions/$id', data: request.toJson());
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _apiService.delete('/transactions/$id');
  }
}