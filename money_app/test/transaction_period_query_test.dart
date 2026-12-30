import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/finance/finance_calculator.dart';
import 'package:money_app/core/network/api_service.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';

/// Kỳ "Tương lai" cố ý để `endDate = null` ("từ bây giờ trở đi"). Datasource từng chỉ
/// gửi ngày khi có **cả hai** mốc, nên tab Tương lai không gửi mốc nào và API trả về
/// giao dịch mới nhất của mọi thời điểm — tab tương lai đầy giao dịch cũ.
void main() {
  late _RecordingApiService api;
  late TransactionRemoteDataSourceImpl datasource;

  setUp(() {
    api = _RecordingApiService();
    datasource = TransactionRemoteDataSourceImpl(api);
  });

  test('kỳ tương lai gửi startDate dù không có endDate', () async {
    final from = DateTime.utc(2026, 8, 22, 14, 30);

    await datasource.getTransactions(startDate: from, endDate: null);

    expect(api.lastQuery['startDate'], from.toIso8601String());
    expect(api.lastQuery.containsKey('endDate'), isFalse);
  });

  test('kỳ có mốc kết thúc mà không có mốc bắt đầu vẫn gửi endDate', () async {
    final to = DateTime.utc(2026, 8, 31, 23, 59, 59);

    await datasource.getTransactions(startDate: null, endDate: to);

    expect(api.lastQuery['endDate'], to.toIso8601String());
    expect(api.lastQuery.containsKey('startDate'), isFalse);
  });

  test('kỳ trọn vẹn gửi cả hai mốc', () async {
    final from = DateTime.utc(2026, 8, 1);
    final to = DateTime.utc(2026, 8, 31, 23, 59, 59);

    await datasource.getTransactions(startDate: from, endDate: to);

    expect(api.lastQuery['startDate'], from.toIso8601String());
    expect(api.lastQuery['endDate'], to.toIso8601String());
  });

  test('xem toàn bộ lịch sử thì không gửi mốc nào', () async {
    await datasource.getTransactions();

    expect(api.lastQuery.containsKey('startDate'), isFalse);
    expect(api.lastQuery.containsKey('endDate'), isFalse);
  });

  group('chuyển ví không phải thu nhập cũng không phải chi tiêu', () {
    final rows = [
      _row(type: TxnType.income, amount: 1000),
      _row(type: TxnType.expense, amount: 400),
      _row(type: TxnType.transferIn, amount: 5000),
      _row(type: TxnType.transferOut, amount: 5000),
    ];

    test('hai vế chuyển ví nằm riêng, không cộng vào tiền vào/ra', () {
      final totals = FinanceCalculator.totals(rows: rows, currency: 'VND');

      expect(totals.income, 1000);
      expect(totals.expense, 400);
      expect(totals.transferIn, 5000);
      expect(totals.transferOut, 5000);
      expect(totals.hasTransfers, isTrue);
    });

    /// Đây chính là ca người dùng báo: ví tiết kiệm chỉ nhận tiền chuyển, phần tóm tắt
    /// hiện 0/0 ngay trên một dòng cộng tiền và trông như hỏng.
    test('ví chỉ có tiền chuyển vào: thu chi bằng 0 nhưng có ghi nhận chuyển ví', () {
      final totals = FinanceCalculator.totals(
        rows: [_row(type: TxnType.transferIn, amount: 500000, walletId: 'tiet-kiem')],
        currency: 'VND',
        walletId: 'tiet-kiem',
      );

      expect(totals.income, 0);
      expect(totals.expense, 0);
      expect(totals.transferIn, 500000);
      expect(totals.hasTransfers, isTrue);
      expect(totals.count, 1, reason: 'dòng đó vẫn nằm trong sổ giao dịch');
    });

    test('không có chuyển ví thì không có gì để giải thích', () {
      final totals = FinanceCalculator.totals(
        rows: [_row(type: TxnType.expense, amount: 100)],
        currency: 'VND',
      );

      expect(totals.hasTransfers, isFalse);
    });
  });
}

TxnRow _row({
  required int type,
  required int amount,
  String walletId = 'w-1',
  String currency = 'VND',
}) =>
    TxnRow(
      walletId: walletId,
      amount: amount,
      type: type,
      date: DateTime.utc(2026, 8, 10),
      currency: currency,
    );

/// Chỉ ghi lại query của lượt gọi cuối; mọi thứ khác không dùng tới.
class _RecordingApiService implements ApiService {
  Map<String, dynamic> lastQuery = {};

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    lastQuery = queryParameters ?? {};
    return Response(
      requestOptions: RequestOptions(path: path),
      data: <dynamic>[],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
