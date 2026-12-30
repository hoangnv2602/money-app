import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';

/// Dòng chuyển tiền trong sổ: tiêu đề nói **chiều tiền**, dòng nhỏ nói **ví bên kia**.
///
/// Trước đây cả hai vế lấy thẳng `description` do server sinh
/// ("Chuyển tiền: Tiền mặt → Momo"), nên tiêu đề dài và nhắc lại đúng thứ đáng lẽ nằm ở
/// dòng nhỏ. Suy từ loại giao dịch nên dòng cũ trong máy cũng hiện đúng.
void main() {
  Transaction transfer({
    required TransactionType type,
    String? counterWalletName,
    String description = 'Chuyển tiền: Tiền mặt → Momo',
    String? note,
  }) =>
      Transaction(
        id: 't-1',
        walletId: 'w-1',
        walletName: 'Tiền mặt',
        description: description,
        amount: 250000,
        type: type,
        transactionDate: DateTime.utc(2026, 8, 22),
        note: note,
        counterWalletId: 'w-2',
        counterWalletName: counterWalletName,
        createdAt: DateTime.utc(2026, 8, 22),
      );

  test('vế chuyển đi: tiêu đề "Chuyển tiền", dòng nhỏ là ví đích', () {
    final tx = transfer(
      type: TransactionType.transferOut,
      counterWalletName: 'Momo',
    );

    expect(tx.title, 'Chuyển tiền');
    expect(tx.subtitle, 'Đến Momo');
  });

  test('vế nhận về: tiêu đề "Nhận tiền", dòng nhỏ là ví nguồn', () {
    final tx = transfer(
      type: TransactionType.transferIn,
      counterWalletName: 'Tiền mặt',
      description: 'Nhận tiền chuyển',
    );

    expect(tx.title, 'Nhận tiền');
    expect(tx.subtitle, 'Từ Tiền mặt');
  });

  test('có ghi chú thì hiện cả ví bên kia lẫn ghi chú', () {
    final tx = transfer(
      type: TransactionType.transferOut,
      counterWalletName: 'Momo',
      note: 'trả nợ bạn',
    );

    expect(tx.subtitle, 'Đến Momo • trả nợ bạn');
  });

  /// Dòng cũ ghi trước khi đổi cách đặt tên vẫn phải hiện gọn.
  test('dòng cũ mang description dài vẫn hiện tiêu đề ngắn', () {
    final tx = transfer(
      type: TransactionType.transferOut,
      counterWalletName: 'Momo',
      description: 'Chuyển tiền: Tiền mặt → Momo',
    );

    expect(tx.title, 'Chuyển tiền');
    expect(tx.subtitle, isNot(contains('→')));
  });

  test('thiếu tên ví bên kia thì không hiện dòng nhỏ rỗng', () {
    final tx = transfer(type: TransactionType.transferOut);

    expect(tx.title, 'Chuyển tiền');
    expect(tx.subtitle, isNull);
  });

  test('giao dịch thường không bị đổi: tiêu đề vẫn là tên danh mục', () {
    final tx = Transaction(
      id: 't-2',
      walletId: 'w-1',
      categoryName: 'Ăn uống',
      description: 'Ăn trưa',
      amount: 50000,
      type: TransactionType.expense,
      transactionDate: DateTime.utc(2026, 8, 22),
      note: 'quán cũ',
      createdAt: DateTime.utc(2026, 8, 22),
    );

    expect(tx.title, 'Ăn uống');
    expect(tx.subtitle, 'quán cũ');
  });
}
