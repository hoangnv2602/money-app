import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/xlsx_writer.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/services/export_filter.dart';
import 'package:money_app/features/transaction/domain/services/transaction_csv_exporter.dart';
import 'package:money_app/features/transaction_import/domain/table_reader.dart';

Transaction _txn(String id, DateTime date,
        {TransactionType type = TransactionType.expense,
        String walletId = 'w',
        double amount = 50000,
        String? note}) =>
    Transaction(
      id: id,
      walletId: walletId,
      categoryId: 'c',
      description: '',
      amount: amount,
      type: type,
      transactionDate: date,
      note: note,
      createdAt: date,
    );

void main() {
  List<String> ids(ExportFilter filter, List<Transaction> all) =>
      filter.apply(all).map((t) => t.id).toList();

  test('lọc ngày tính cả hai đầu, thiếu mốc nào thì không giới hạn phía đó', () {
    final all = [
      _txn('trước', DateTime(2026, 11, 30, 23, 59)),
      _txn('đầu', DateTime(2026, 12, 1)),
      _txn('cuối', DateTime(2026, 12, 31, 23, 59)),
      _txn('sau', DateTime(2027, 1, 1)),
    ];
    final from = DateTime(2026, 12, 1, 15);
    final to = DateTime(2026, 12, 31);

    expect(ids(ExportFilter(from: from, to: to), all), ['đầu', 'cuối']);
    expect(ids(ExportFilter(from: from), all), ['đầu', 'cuối', 'sau']);
    expect(ids(ExportFilter(to: to), all), ['trước', 'đầu', 'cuối']);
  });

  test('lọc ví và loại; chuyển ví chỉ có khi chọn tất cả', () {
    final day = DateTime(2026, 12, 1);
    final all = [
      _txn('chi', day),
      _txn('chi ví khác', day, walletId: 'x'),
      _txn('thu', day, type: TransactionType.income),
      _txn('vay', day, type: TransactionType.debt),
      _txn('trả', day, type: TransactionType.debtOut),
      _txn('chuyển', day, type: TransactionType.transferOut),
    ];

    expect(ids(const ExportFilter(walletId: 'w', type: ExportType.expense), all), ['chi']);
    expect(ids(const ExportFilter(type: ExportType.debt), all), ['vay', 'trả']);
    expect(ids(const ExportFilter(type: ExportType.income), all), ['thu']);
    expect(ids(const ExportFilter(), all), hasLength(6));
  });

  test('file Excel đọc lại đúng ngày, số và chữ', () {
    final bytes = XlsxWriter.write(
      TransactionCsvExporter.rows(
        [
          _txn('a', DateTime(2026, 12, 5, 9), note: 'Phở <bò> & "trà" \u0007\n2 suất'),
          _txn('b', DateTime(2026, 12, 4), amount: 12.5, type: TransactionType.income),
        ],
        {'w': 'VND'},
        walletNameById: {'w': 'Tiền mặt'},
        categoryNameById: {'c': 'Ăn uống'},
      ),
      sheetName: 'Giao dịch',
    );
    // Mở file này bằng chương trình khác để chắc nó hợp lệ, không chỉ hợp với bộ đọc của app.
    if (Platform.environment['XLSX_OUT'] case final path?) File(path).writeAsBytesSync(bytes);

    final rows = TableReader.read(bytes);
    expect(rows[0].take(3), ['Ngày', 'Ví', 'Loại giao dịch']);
    expect(rows[1].take(7), [
      DateTime(2026, 12, 5),
      'Tiền mặt',
      'Chi tiêu',
      'Ăn uống',
      -50000,
      'VND',
      'Phở <bò> & "trà" \n2 suất',
    ]);
    expect(rows[2][4], 12.5);
  });
}
