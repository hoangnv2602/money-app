import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';

/// Một dòng giao dịch hiện tên danh mục ở dòng chính, ghi chú ở dòng nhỏ bên dưới.
Transaction txn({
  String description = 'Ăn uống',
  String? categoryName = 'Ăn uống',
  String? note,
  TransactionType type = TransactionType.expense,
}) =>
    Transaction(
      id: 'tx-1',
      walletId: 'w-1',
      categoryName: categoryName,
      description: description,
      amount: 50000,
      type: type,
      transactionDate: DateTime(2026, 8, 16),
      note: note,
      createdAt: DateTime(2026, 8, 16),
    );

void main() {
  test('dòng chính là tên danh mục', () {
    expect(txn(categoryName: 'Hoá đơn & Tiện ích').title, 'Hoá đơn & Tiện ích');
  });

  test('dòng phụ là ghi chú người dùng gõ', () {
    expect(
      txn(categoryName: 'Hoá đơn & Tiện ích', note: 'Youtube ngày 19').subtitle,
      'Youtube ngày 19',
    );
  });

  test('không có ghi chú thì không có dòng phụ', () {
    expect(txn(note: null).subtitle, isNull);
  });

  /// Dữ liệu cũ được ghi khi form còn nhét ghi chú vào cả hai trường.
  test('ghi chú trùng hệt tên thì không lặp lại ở dòng dưới', () {
    expect(txn(description: 'Đi chợ', categoryName: 'Đi chợ', note: 'Đi chợ').subtitle,
        isNull);
  });

  test('dữ liệu cũ có mô tả riêng thì vẫn dùng làm dòng phụ', () {
    expect(
      txn(categoryName: 'Đi Chợ', description: 'Cà thẻ 13/7: mắm nha trang 584').subtitle,
      'Cà thẻ 13/7: mắm nha trang 584',
    );
  });

  test('thiếu tên danh mục thì lùi về mô tả', () {
    expect(txn(categoryName: null, description: 'Khoản chi').title, 'Khoản chi');
  });

  /// Chuyển tiền không có danh mục, và mô tả do server sinh nên không dùng làm tiêu đề:
  /// tiêu đề nói chiều tiền, ví bên kia xuống dòng nhỏ. Chi tiết ở transfer_display_test.
  test('chuyển tiền dùng nhãn theo chiều tiền, không lấy mô tả làm tiêu đề', () {
    final transfer = txn(
      categoryName: null,
      description: 'Chuyển tiền từ Tiền mặt sang Vietcombank',
      type: TransactionType.transferOut,
    );

    expect(transfer.title, 'Chuyển tiền');
    expect(transfer.subtitle, isNull, reason: 'không có tên ví bên kia thì không có gì để nói');
  });
}
