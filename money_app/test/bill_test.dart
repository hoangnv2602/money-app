import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/recurring_transaction/domain/entities/recurring_transaction.dart';

/// Các ca giống `RecurrenceScheduleTests` bên api/: hai bên phải ra cùng một ngày.
void main() {
  final due = DateTime(2026, 12, 31, 9, 30);

  RecurringTransaction bill({
    RecurringFrequency frequency = RecurringFrequency.monthly,
    int? dayOfMonth = 31,
    DateTime? endDate,
    bool isBill = true,
  }) =>
      RecurringTransaction(
        id: 'b',
        customerId: 'k',
        walletId: 'w',
        categoryId: 'c',
        amount: 1,
        description: 'Internet',
        frequency: frequency,
        dayOfMonth: dayOfMonth,
        nextOccurrence: due,
        endDate: endDate,
        isBill: isBill,
        createdAt: due,
      );

  test('trả xong thì sang kỳ sau, ngày 31 không trôi qua tháng ngắn', () {
    final january = bill().completeOccurrence(due);
    expect(january.nextOccurrence, DateTime(2027, 1, 31, 9, 30));
    expect(january.lastRunDate, due);

    final february = january.completeOccurrence(january.nextOccurrence);
    expect(february.nextOccurrence, DateTime(2027, 2, 28, 9, 30));
    expect(february.completeOccurrence(february.nextOccurrence).nextOccurrence,
        DateTime(2027, 3, 31, 9, 30));
  });

  test('kỳ đã trả rồi thì trả lại không nhảy thêm kỳ', () {
    final paid = bill().completeOccurrence(due);
    expect(paid.completeOccurrence(due), paid);
  });

  test('giao dịch tự ghi không trả tay được', () {
    final rule = bill(isBill: false);
    expect(rule.completeOccurrence(due), rule);
  });

  test('chu kỳ khác tháng', () {
    DateTime next(RecurringFrequency f, [int? day]) =>
        bill(frequency: f, dayOfMonth: day).completeOccurrence(due).nextOccurrence;

    expect(next(RecurringFrequency.daily), DateTime(2027, 1, 1, 9, 30));
    expect(next(RecurringFrequency.weekly), DateTime(2027, 1, 7, 9, 30));
    expect(next(RecurringFrequency.biWeekly), DateTime(2027, 1, 14, 9, 30));
    expect(next(RecurringFrequency.quarterly, 31), DateTime(2027, 3, 31, 9, 30));
    expect(next(RecurringFrequency.yearly, 31), DateTime(2027, 12, 31, 9, 30));
  });

  test('qua ngày kết thúc thì hoá đơn tự kết thúc', () {
    expect(bill(endDate: DateTime(2027, 1, 15)).completeOccurrence(due).isActive, isFalse);
    expect(bill(endDate: DateTime(2027, 2, 15)).completeOccurrence(due).isActive, isTrue);
  });

  test('đổi ngày trả thì kỳ đang chờ dời theo', () {
    expect(bill(dayOfMonth: 5).alignedToDayOfMonth().nextOccurrence, DateTime(2026, 12, 5, 9, 30));
    expect(bill(dayOfMonth: 5, isBill: false).alignedToDayOfMonth().nextOccurrence, due);
  });

  test('đếm ngày theo lịch chứ không theo giờ', () {
    expect(bill().daysUntilDue(DateTime(2026, 12, 30, 23, 59)), 1);
    expect(bill().daysUntilDue(DateTime(2026, 12, 31, 23, 59)), 0);
    expect(bill().daysUntilDue(DateTime(2027, 1, 2, 0, 1)), -2);
  });

  test('lưu vào máy rồi đọc lại còn đủ', () {
    final original = bill(endDate: DateTime(2027, 6, 1));
    final restored = RecurringTransaction.fromJson(original.toCacheJson());
    expect(restored.isBill, isTrue);
    expect(restored.endDate!.isAtSameMomentAs(original.endDate!), isTrue);
  });
}
