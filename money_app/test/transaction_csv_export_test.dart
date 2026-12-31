import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/services/transaction_csv_exporter.dart';

Transaction _txn({
  String id = 'tx-1',
  String walletId = 'w-1',
  String? walletName = 'Tiền mặt',
  String? categoryName = 'Ăn uống',
  double amount = 50000,
  TransactionType type = TransactionType.expense,
  DateTime? transactionDate,
  String? note,
}) =>
    Transaction(
      id: id,
      walletId: walletId,
      walletName: walletName,
      categoryName: categoryName,
      description: 'Giao dịch',
      amount: amount,
      type: type,
      transactionDate: transactionDate ?? DateTime(2026, 8, 16),
      note: note,
      createdAt: DateTime(2026, 8, 16),
    );

void main() {
  test('có BOM và dòng tiêu đề tiếng Việt', () {
    final csv = TransactionCsvExporter.build([], {});

    expect(csv, startsWith('﻿Ngày,Ví,Loại giao dịch,Danh mục,Số tiền,Đơn vị tiền,Ghi chú,Người vay/cho vay,Hạn trả'));
  });

  test('chi tiêu ra số âm, thu nhập ra số dương — khớp chiều số dư ví', () {
    final csv = TransactionCsvExporter.build([
      _txn(type: TransactionType.expense, amount: 50000),
      _txn(type: TransactionType.income, amount: 100000, categoryName: 'Lương'),
    ], {'w-1': 'VND'});

    expect(csv, contains('-50000,VND'));
    expect(csv, contains(',100000,VND'));
  });

  test('chuyển tiền không có danh mục và trả nợ/cho vay tính là số âm', () {
    final csv = TransactionCsvExporter.build([
      _txn(type: TransactionType.transferOut, amount: 20000, categoryName: 'Bất kỳ'),
      _txn(type: TransactionType.debtOut, amount: 30000, categoryName: 'Trả nợ'),
    ], {'w-1': 'VND'});

    expect(csv, contains('Chuyển đi,,-20000'));
    expect(csv, contains('Vay/Nợ,Trả nợ,-30000'));
  });

  test('trường có dấu phẩy hoặc dấu ngoặc kép được escape đúng chuẩn CSV', () {
    final csv = TransactionCsvExporter.build([
      _txn(note: 'Ăn trưa, có "khuyến mãi"'),
    ], {});

    expect(csv, contains('"Ăn trưa, có ""khuyến mãi"""'));
  });

  test('sắp xếp mới nhất trước', () {
    final csv = TransactionCsvExporter.build([
      _txn(id: 'old', transactionDate: DateTime(2026, 1, 1), note: 'cũ'),
      _txn(id: 'new', transactionDate: DateTime(2026, 8, 1), note: 'mới'),
    ], {});

    final lines = csv.split('\n');
    expect(lines[1], contains('mới'));
    expect(lines[2], contains('cũ'));
  });

  test('tra tên ví/danh mục theo id khi đọc từ cache máy không có sẵn tên', () {
    // Cache SQLite ở máy chỉ giữ walletId/categoryId, không giữ tên — đây là hình dạng
    // dữ liệu thật khi đọc lại từ local, không phải dữ liệu vừa nhận từ API.
    final fromCache = Transaction(
      id: 'tx-1',
      walletId: 'w-1',
      categoryId: 'c-1',
      description: 'Giao dịch',
      amount: 50000,
      type: TransactionType.expense,
      transactionDate: DateTime(2026, 8, 16),
      createdAt: DateTime(2026, 8, 16),
    );

    final csv = TransactionCsvExporter.build(
      [fromCache],
      {'w-1': 'VND'},
      walletNameById: {'w-1': 'Tiền mặt'},
      categoryNameById: {'c-1': 'Ăn uống'},
    );

    expect(csv, contains('Tiền mặt,Chi tiêu,Ăn uống,-50000,VND'));
  });

  test('ghi rõ đơn vị tiền theo từng ví, không lẫn ví khác loại tiền', () {
    final csv = TransactionCsvExporter.build([
      _txn(walletId: 'vnd-wallet', amount: 100000),
      _txn(walletId: 'usd-wallet', amount: 40),
    ], {'vnd-wallet': 'VND', 'usd-wallet': 'USD'});

    expect(csv, contains('100000,VND'));
    expect(csv, contains('40,USD'));
  });
}
