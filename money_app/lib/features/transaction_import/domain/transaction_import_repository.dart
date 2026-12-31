import '../../transaction/domain/requests/create_transaction_request.dart';

abstract class TransactionImportRepository {
  /// Ghi tất cả hoặc không ghi gì. Trả về id để hoàn tác được.
  Future<List<String>> importAll(List<CreateTransactionRequest> requests);

  Future<void> undo(List<String> ids);
}
