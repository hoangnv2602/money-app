import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/finance/finance_calculator.dart';

/// Giao dịch điều chỉnh số dư phải cư xử giống hai vế chuyển ví: đổi số dư ví thật,
/// nhưng đứng ngoài mọi thống kê thu/chi — không thì "Thu nhập ròng" của một tháng bị
/// thổi phồng chỉ vì người dùng vá lại một khoản ghi thiếu trước đó.
void main() {
  const walletId = 'w1';
  const currency = 'VND';

  TxnRow row(int type, int amount) => TxnRow(
        walletId: walletId,
        amount: amount,
        type: type,
        date: DateTime(2026, 8, 1),
        currency: currency,
      );

  test('điều chỉnh tăng cộng vào số dư ví, điều chỉnh giảm trừ đi', () {
    final balance = FinanceCalculator.walletBalance(
      walletId: walletId,
      initialBalance: 1000000,
      rows: [
        row(TxnType.adjustmentIncrease, 500000),
        row(TxnType.adjustmentDecrease, 200000),
      ],
      upTo: DateTime(2026, 8, 2),
    );

    expect(balance, 1000000 + 500000 - 200000);
  });

  test('khoản ghi trước cho ngày sau chưa làm số dư đổi', () {
    int balanceOn(DateTime upTo) => FinanceCalculator.walletBalance(
          walletId: walletId,
          initialBalance: 1000000,
          rows: [row(TxnType.expense, 300000)],
          upTo: upTo,
        );

    expect(balanceOn(DateTime(2026, 7, 31, 23, 59, 59)), 1000000);
    expect(balanceOn(DateTime(2026, 8, 1, 23, 59, 59)), 700000);
  });

  test('không tính vào thu/chi dù có làm đổi số dư', () {
    final totals = FinanceCalculator.totals(
      rows: [
        row(TxnType.income, 300000),
        row(TxnType.adjustmentIncrease, 500000),
        row(TxnType.adjustmentDecrease, 200000),
      ],
      currency: currency,
    );

    expect(totals.income, 300000);
    expect(totals.expense, 0);
    expect(totals.adjustmentIncrease, 500000);
    expect(totals.adjustmentDecrease, 200000);
    expect(totals.hasAdjustments, isTrue);
    // Bốn giao dịch đếm hết, kể cả hai khoản điều chỉnh — giống cách hai vế chuyển ví
    // vẫn được đếm dù không cộng vào thu/chi.
    expect(totals.count, 3);
  });

  test('balanceUpTo cũng tính điều chỉnh giống walletBalance', () {
    final delta = FinanceCalculator.balanceUpTo(
      rows: [
        row(TxnType.adjustmentIncrease, 500000),
        row(TxnType.adjustmentDecrease, 200000),
      ],
      currency: currency,
      walletIds: {walletId},
    );

    expect(delta, 500000 - 200000);
  });

  test('isAdjustment/isRealCashFlow phân loại đúng', () {
    expect(TxnType.isAdjustment(TxnType.adjustmentIncrease), isTrue);
    expect(TxnType.isAdjustment(TxnType.adjustmentDecrease), isTrue);
    expect(TxnType.isAdjustment(TxnType.income), isFalse);
    expect(TxnType.isRealCashFlow(TxnType.adjustmentIncrease), isFalse);
    expect(TxnType.isRealCashFlow(TxnType.adjustmentDecrease), isFalse);
  });
}
