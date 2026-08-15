import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';

void main() {
  group('TransactionType', () {
    test('maps enum values to the API integer codes', () {
      expect(TransactionType.income.value, 1);
      expect(TransactionType.expense.value, 2);
      expect(TransactionType.debt.value, 3);
    });

    test('maps API integer codes back to enum values', () {
      expect(TransactionTypeExtension.fromValue(1), TransactionType.income);
      expect(TransactionTypeExtension.fromValue(2), TransactionType.expense);
      expect(TransactionTypeExtension.fromValue(3), TransactionType.debt);
    });

    test('falls back to expense for unknown codes', () {
      expect(TransactionTypeExtension.fromValue(99), TransactionType.expense);
    });
  });
}
