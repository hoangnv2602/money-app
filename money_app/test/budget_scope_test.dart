import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/finance/finance_calculator.dart';
import 'package:money_app/core/settings/month_start_cubit.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/entities/budget_overview.dart';
import 'package:money_app/features/budget/domain/entities/budget_period_calculator.dart';
import 'package:money_app/features/budget/domain/entities/budget_period_type.dart';
import 'package:money_app/features/budget/domain/entities/budget_projection.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_period.dart';

final _now = DateTime(2026, 12, 22, 9);

Budget _budget(
  String id, {
  List<String> categories = const [],
  bool remaining = false,
  Set<String> elsewhere = const {},
  Map<String, String> parents = const {},
  String? walletId,
  double amount = 100,
  DateTime? start,
  DateTime? end,
  bool recurring = false,
}) =>
    Budget(
      id: id,
      name: id,
      walletId: walletId,
      categoryId: categories.firstOrNull,
      extraCategoryIds: categories.skip(1).toList(),
      isRemaining: remaining,
      budgetedElsewhere: elsewhere,
      categoryParents: parents,
      amount: amount,
      spentAmount: 0,
      remainingAmount: amount,
      periodType: BudgetPeriodType.month,
      startDate: start ?? DateTime(2026, 12, 1),
      endDate: end ?? DateTime(2026, 12, 31),
      isRecurring: recurring,
      createdAt: _now,
    );

TxnRow _expense(String? categoryId, int amount, {String? by, DateTime? date}) => TxnRow(
      walletId: 'w',
      categoryId: categoryId,
      amount: amount,
      type: TxnType.expense,
      date: date ?? DateTime(2026, 12, 5),
      currency: 'VND',
      createdByName: by,
    );

void main() {
  tearDown(() => MonthStart.day = 1);

  group('phạm vi ngân sách', () {
    final rows = [
      _expense('an', 1),
      _expense('an-trua', 10),
      _expense('choi', 100),
      _expense('khac', 1000),
      _expense(null, 10000),
    ];
    int spent({Set<String> only = const {}, Set<String> except = const {}}) =>
        FinanceCalculator.spent(
          rows: rows,
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 31),
          currency: 'VND',
          now: _now,
          categoryIds: only,
          exceptCategoryIds: except,
          categoryParents: const {'an-trua': 'an'},
        );

    test('nhiều danh mục cộng chung, kèm danh mục con', () {
      expect(spent(only: {'an', 'choi'}), 111);
    });

    test('phần còn lại cộng với các ngân sách riêng đúng bằng tổng', () {
      const budgeted = {'an', 'choi'};
      expect(spent(except: budgeted), 11000, reason: 'gồm cả khoản không có danh mục');
      expect(spent(only: budgeted) + spent(except: budgeted), spent());
    });

    test('chung một danh mục là trùng phạm vi, dù danh sách khác nhau', () {
      final food = _budget('a', categories: ['an', 'choi']);
      expect(food.sharesScopeWith(_budget('b', categories: ['choi', 'khac'])), isTrue);
      expect(food.sharesScopeWith(_budget('b', categories: ['khac'])), isFalse);
      expect(food.sharesScopeWith(_budget('b', categories: ['an'], walletId: 'w')), isFalse);

      final overall = _budget('tong');
      final remaining = _budget('con-lai', remaining: true);
      expect(overall.sharesScopeWith(remaining), isFalse);
      expect(remaining.sharesScopeWith(_budget('x', remaining: true)), isTrue);
      expect(overall.sharesScopeWith(food), isFalse);
    });

    test('cộng hạn mức: "còn lại" cộng được, ngân sách nằm gọn trong ngân sách khác thì bỏ', () {
      List<String> ids(List<Budget> b) => [for (final x in BudgetOverview.summable(b)) x.id];
      final food = _budget('an', categories: ['an', 'choi']);
      final lunch = _budget('trua', categories: ['an-trua'], parents: {'an-trua': 'an'});
      final mixed =
          _budget('lan', categories: ['an-trua', 'khac'], parents: {'an-trua': 'an'});
      final remaining = _budget('con-lai', remaining: true, elsewhere: {'an', 'choi'});

      expect(ids([food, lunch, remaining]), ['an', 'con-lai']);
      expect(ids([food, mixed]), ['an', 'lan'], reason: '"khác" không nằm trong ngân sách kia');
      expect(ids([_budget('tong'), food, remaining]), ['tong']);
    });

    test('khoản chi trừ vào "còn lại" khi danh mục chưa có ngân sách riêng', () {
      final budgets = [
        _budget('tong'),
        _budget('con-lai', remaining: true, elsewhere: {'an'}),
        _budget('an', categories: ['choi', 'an']),
      ];
      String? hit(String id, [String? parent]) => BudgetOverview.affectedBy(budgets,
              categoryId: id, parentCategoryId: parent, walletId: 'w', currency: 'VND', date: _now)
          ?.id;

      expect(hit('khac'), 'con-lai');
      expect(hit('an'), 'an');
      expect(hit('an-trua', 'an'), 'an');
    });
  });

  group('ngày bắt đầu tháng', () {
    test('sổ giao dịch: tháng này từ 25/11, các tháng nối liền nhau', () {
      MonthStart.day = 25;
      ({DateTime? start, DateTime? end}) at(int i) =>
          TransactionPeriod.range(PeriodMode.month, i, now: _now);

      expect(at(1).start, DateTime(2026, 11, 25));
      expect(at(2), (start: DateTime(2026, 10, 25), end: DateTime(2026, 11, 24, 23, 59, 59)));
      expect(TransactionPeriod.label(PeriodMode.month, 3, now: _now), '25/09 - 24/10');
      expect(TransactionPeriod.count(PeriodMode.month, DateTime(2026, 9, 24), now: _now), 5,
          reason: 'tương lai + 25/11, 25/10, 25/9, 25/8');
    });

    test('đúng ngày bắt đầu là sang tháng mới; quý và năm không đổi', () {
      MonthStart.day = 25;
      expect(MonthStart.of(DateTime(2026, 12, 24)), DateTime(2026, 11, 25));
      expect(MonthStart.of(DateTime(2026, 12, 25)), DateTime(2026, 12, 25));
      expect(MonthStart.of(DateTime(2027, 1, 3)), DateTime(2026, 12, 25));
      expect(TransactionPeriod.range(PeriodMode.year, 1, now: _now).start, DateTime(2026));
    });

    test('ngân sách tháng: cùng kỳ với server, qua tháng 2 và cuối năm', () {
      MonthStart.day = 28;
      (DateTime, DateTime) month(DateTime d) =>
          BudgetPeriodCalculator.compute(BudgetPeriodType.month, referenceDate: d);

      expect(month(DateTime(2027, 2, 27)), (DateTime(2027, 1, 28), DateTime(2027, 2, 27)));
      expect(month(DateTime(2026, 12, 31)), (DateTime(2026, 12, 28), DateTime(2027, 1, 27)));
    });

    test('kỳ dự kiến giữ ngày bắt đầu của ngân sách, không theo cài đặt mới', () {
      final old = _budget('a',
          remaining: true,
          recurring: true,
          start: DateTime(2026, 11, 25),
          end: DateTime(2026, 12, 24));

      final next = BudgetProjection.inRange([old], DateTime(2027, 1, 1), DateTime(2027, 1, 31));
      expect([for (final b in next) (b.startDate, b.endDate)], [
        (DateTime(2026, 12, 25), DateTime(2027, 1, 24)),
        (DateTime(2027, 1, 25), DateTime(2027, 2, 24)),
      ]);
      expect(next.first.isRemaining, isTrue);
    });
  });

  test('thu chi theo người ghi cộng lại bằng tổng của kỳ', () {
    final rows = [
      _expense('an', 100),
      _expense('an', 30, by: 'Lan'),
      _expense('an', 5, by: 'Lan', date: DateTime(2026, 11, 5)),
    ];
    final start = DateTime(2026, 12, 1);
    final members = FinanceCalculator.memberTotals(
        rows: rows, currency: 'VND', walletId: 'w', start: start);

    expect(members.map((k, v) => MapEntry(k, v.expense)), {null: 100, 'Lan': 30});
    expect(FinanceCalculator.totals(rows: rows, currency: 'VND', walletId: 'w', start: start).expense,
        130);
  });
}
