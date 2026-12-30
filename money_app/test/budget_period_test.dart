import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/calendar_date.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/entities/budget_period_type.dart';
import 'package:money_app/features/budget/domain/entities/budget_projection.dart';
import 'package:money_app/features/budget/domain/requests/create_budget_request.dart';

Budget _budget({
  String id = 'b',
  String? categoryId = 'an-uong',
  BudgetPeriodType type = BudgetPeriodType.month,
  required DateTime start,
  required DateTime end,
  bool recurring = true,
}) =>
    Budget(
      id: id,
      name: 'Ăn uống',
      amount: 1000,
      spentAmount: 0,
      periodType: type,
      startDate: start,
      endDate: end,
      isRecurring: recurring,
      categoryId: categoryId,
      createdAt: DateTime(2026),
    );

void main() {
  group('ngày lịch giữ nguyên ngày qua mọi múi giờ', () {
    test('kỳ tuỳ chỉnh 10–20/9 gửi đi vẫn là 10–20/9', () {
      final json = CreateBudgetRequest(
        name: 'Chuyến đi',
        amount: 1,
        periodType: BudgetPeriodType.custom,
        startDate: DateTime(2026, 9, 10),
        endDate: DateTime(2026, 9, 20),
      ).toJson();

      expect(json['startDate'], '2026-09-10T00:00:00.000Z');
      expect(json['endDate'], '2026-09-20T00:00:00.000Z');
    });

    test('mốc thứ Hai lúc nửa đêm không bị lùi về Chủ nhật tuần trước', () {
      final json = CreateBudgetRequest(
        name: 'Tuần',
        amount: 1,
        periodType: BudgetPeriodType.week,
        referenceDate: DateTime(2027, 11, 15),
      ).toJson();

      expect(json['referenceDate'], '2027-11-15T00:00:00.000Z');
    });

    test('đọc về đúng ngày server gửi', () {
      expect(CalendarDate.parse('2026-09-01T00:00:00Z'), DateTime(2026, 9, 1));
    });
  });

  group('kỳ giao với khoảng đang xem', () {
    test('tuần nằm trọn trong tháng mà không chứa ngày 15 vẫn hiện', () {
      final week = _budget(
        type: BudgetPeriodType.week,
        start: DateTime(2026, 9, 21),
        end: DateTime(2026, 9, 27),
        recurring: false,
      );

      expect(
        BudgetProjection.inRange([week], DateTime(2026, 9, 1), DateTime(2026, 9, 30)),
        [week],
      );
    });

    test('ngày đầu và ngày cuối đều thuộc kỳ, kể cả bản ghi cũ mang mốc 07:00', () {
      final b = _budget(start: DateTime(2026, 9, 1, 7), end: DateTime(2026, 9, 30, 7));

      expect(b.coversDate(DateTime(2026, 9, 1)), isTrue);
      expect(b.coversDate(DateTime(2026, 9, 30, 23)), isTrue);
      expect(b.coversDate(DateTime(2026, 10, 1)), isFalse);
    });
  });

  group('kỳ dự kiến của ngân sách lặp lại', () {
    final december = _budget(start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 31));

    test('xem tháng sau thấy đúng một kỳ dự kiến trỏ về bản gốc', () {
      final result =
          BudgetProjection.inRange([december], DateTime(2027, 2, 1), DateTime(2027, 2, 28));

      expect(result, hasLength(1));
      expect(result.single.projectedFrom, december);
      expect(result.single.startDate, DateTime(2027, 2, 1));
      expect(result.single.endDate, DateTime(2027, 2, 28));
    });

    test('kỳ đã có thật thì không vẽ thêm bản dự kiến', () {
      final january =
          _budget(id: 'b2', start: DateTime(2027, 1, 1), end: DateTime(2027, 1, 31));

      expect(
        BudgetProjection.inRange(
            [december, january], DateTime(2027, 1, 1), DateTime(2027, 1, 31)),
        [january],
      );
    });

    test('tắt lặp lại ở kỳ mới nhất là dừng cả chuỗi', () {
      final january = _budget(
          id: 'b2', start: DateTime(2027, 1, 1), end: DateTime(2027, 1, 31), recurring: false);

      expect(
        BudgetProjection.inRange(
            [december, january], DateTime(2027, 2, 1), DateTime(2027, 2, 28)),
        isEmpty,
      );
    });

    test('kỳ tuỳ chỉnh nối tiếp nhau và giữ nguyên độ dài', () {
      final trip = _budget(
        type: BudgetPeriodType.custom,
        start: DateTime(2026, 12, 10),
        end: DateTime(2026, 12, 19),
      );
      final result =
          BudgetProjection.inRange([trip], DateTime(2026, 12, 20), DateTime(2026, 12, 29));

      expect(result.single.startDate, DateTime(2026, 12, 20));
      expect(result.single.endDate, DateTime(2026, 12, 29));
    });
  });
}
