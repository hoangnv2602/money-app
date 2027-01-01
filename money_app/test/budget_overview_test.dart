import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/entities/budget_overview.dart';
import 'package:money_app/features/budget/domain/entities/budget_period_type.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_type_filter.dart';

final _now = DateTime(2026, 12, 22, 9, 41);

Budget _budget({
  String id = 'b',
  String? categoryId = 'an-uong',
  String? parentCategoryId,
  List<String> extra = const [],
  bool remaining = false,
  Set<String> elsewhere = const {},
  String? walletId,
  String currency = 'VND',
  double amount = 1000000,
  double spent = 0,
  BudgetPeriodType type = BudgetPeriodType.month,
  DateTime? start,
  DateTime? end,
}) =>
    Budget(
      id: id,
      name: id,
      categoryId: categoryId,
      extraCategoryIds: extra,
      isRemaining: remaining,
      budgetedElsewhere: elsewhere,
      categoryParents: {?categoryId: ?parentCategoryId},
      walletId: walletId,
      currency: currency,
      amount: amount,
      spentAmount: spent,
      remainingAmount: amount - spent,
      periodType: type,
      startDate: start ?? DateTime(2026, 12, 1),
      endDate: end ?? DateTime(2026, 12, 31),
      createdAt: _now,
    );

Transaction _tx(String categoryId, [TransactionType type = TransactionType.expense]) =>
    Transaction(
      id: '$categoryId-$type',
      walletId: 'w',
      categoryId: categoryId,
      description: '',
      amount: 1,
      type: type,
      transactionDate: _now,
      createdAt: _now,
    );

void main() {
  group('hôm nay còn được chi', () {
    test('chia phần còn lại cho số ngày còn lại, tính cả hôm nay', () {
      final result = BudgetOverview.dailyAllowance([
        _budget(id: 'a', amount: 4500000, spent: 4120000),
        _budget(id: 'b', categoryId: 'di-lai', amount: 1800000, spent: 1460000),
        _budget(id: 'c', categoryId: 'mua-sam', amount: 1200000, spent: 1350000),
      ], 'VND', _now)!;

      expect(result.daysLeft, 10);
      expect(result.remaining, 570000);
      expect(result.perDay, 57000);
    });

    test('không cộng ngân sách khác loại tiền', () {
      final result = BudgetOverview.dailyAllowance([
        _budget(amount: 100000),
        _budget(id: 'usd', categoryId: 'x', currency: 'USD', amount: 500),
      ], 'VND', _now)!;

      expect(result.remaining, 100000);
    });

    test('có ngân sách tổng thì không cộng thêm ngân sách danh mục', () {
      final result = BudgetOverview.dailyAllowance([
        _budget(id: 'tong', categoryId: null, amount: 10000000, spent: 4000000),
        _budget(amount: 3000000, spent: 1000000),
      ], 'VND', _now)!;

      expect(result.remaining, 6000000, reason: 'ngân sách tổng đã gồm cả ăn uống');
    });

    test('có ngân sách danh mục cha thì không cộng thêm ngân sách danh mục con', () {
      final parent = _budget(amount: 3000000, spent: 1000000);
      Budget child({String? walletId}) => _budget(
            id: 'con', categoryId: 'an-trua', parentCategoryId: 'an-uong', //
            walletId: walletId, amount: 500000,
          );
      double remaining(List<Budget> b) =>
          BudgetOverview.dailyAllowance(b, 'VND', _now)!.remaining;

      expect(remaining([parent, child()]), 2000000);
      expect(remaining([child()]), 500000, reason: 'cha chưa có ngân sách thì con đứng riêng');
      expect(remaining([_budget(walletId: 'v1', amount: 100), child(walletId: 'v2')]), 500100,
          reason: 'cha chỉ tính ví khác nên không bao trùm');
    });

    test('vượt hạn mức thì mỗi ngày còn 0, không phải số âm', () {
      final result =
          BudgetOverview.dailyAllowance([_budget(amount: 100, spent: 150)], 'VND', _now)!;

      expect(result.isOver, isTrue);
      expect(result.perDay, 0);
    });

    test('ngày cuối kỳ không chia cho 0', () {
      final result = BudgetOverview.dailyAllowance(
          [_budget(amount: 100)], 'VND', DateTime(2026, 12, 31, 23, 59))!;

      expect(result.daysLeft, 1);
      expect(result.perDay, 100);
    });

    test('không có ngân sách tháng thì không gợi ý gì', () {
      final week = _budget(
        type: BudgetPeriodType.week,
        start: DateTime(2026, 12, 21),
        end: DateTime(2026, 12, 27),
      );
      expect(BudgetOverview.dailyAllowance([week], 'VND', _now), isNull);
    });
  });

  test('mức mỗi ngày của ngoại tệ giữ phần lẻ, làm tròn xuống', () {
    expect(BudgetOverview.perDay(135, 2, 'USD'), 67.5);
    expect(BudgetOverview.perDay(100, 3, 'USD'), 33.33);
    expect(BudgetOverview.perDay(100, 3, 'VND'), 33);
  });

  test('VND đứng đầu danh sách loại tiền', () {
    expect(BudgetOverview.sortCurrencies(['USD', 'EUR', 'VND'], 'VND'), ['VND', 'EUR', 'USD']);
    expect(BudgetOverview.sortCurrencies(['VND', 'EUR', 'USD'], 'USD'), ['USD', 'EUR', 'VND']);
  });

  group('nhịp chi', () {
    test('chi nhanh hơn thời gian trôi qua thì cảnh báo, chậm hơn thì không', () {
      expect(BudgetOverview.pace(_budget(spent: 800000), _now), BudgetPace.fast);
      expect(BudgetOverview.pace(_budget(spent: 600000), _now), BudgetPace.onTrack);
      expect(BudgetOverview.pace(_budget(spent: 1000001), _now), BudgetPace.over);
    });
  });

  test('xem lẫn mọi loại kỳ chỉ giữ tuần đang diễn ra', () {
    Budget week(int day) => _budget(
          id: 'tuan-$day',
          type: BudgetPeriodType.week,
          start: DateTime(2026, 12, day),
          end: DateTime(2026, 12, day + 6),
        );
    final month = _budget();

    expect(
      BudgetOverview.collapseWeeks([month, week(7), week(14), week(21)], _now)
          .map((b) => b.id),
      ['b', 'tuan-21'],
    );
  });

  group('ngân sách bị trừ bởi một khoản chi', () {
    Budget? find(List<Budget> budgets, {String currency = 'VND', DateTime? date}) =>
        BudgetOverview.affectedBy(budgets,
            categoryId: 'an-uong', walletId: 'w', currency: currency, date: date ?? _now);

    final overall = _budget(id: 'tong', categoryId: null);

    test('ưu tiên đúng danh mục, không có thì lấy ngân sách tổng', () {
      expect(find([overall, _budget()])!.id, 'b');
      expect(find([overall, _budget(categoryId: 'khac')])!.id, 'tong');
    });

    test('khoản ở danh mục con: ngân sách con, rồi cha, rồi tổng', () {
      final child = _budget(id: 'con', categoryId: 'an-trua');
      String? hit(List<Budget> budgets) => BudgetOverview.affectedBy(budgets,
              categoryId: 'an-trua', parentCategoryId: 'an-uong', //
              walletId: 'w', currency: 'VND', date: _now)
          ?.id;

      expect(hit([overall, _budget(), child]), 'con');
      expect(hit([overall, _budget()]), 'b');
      expect(hit([overall, _budget(categoryId: 'khac')]), 'tong');
    });

    test('bỏ qua ngân sách khác tiền, khác ví, khác kỳ', () {
      expect(find([_budget()], currency: 'USD'), isNull);
      expect(find([_budget(walletId: 'vi-khac')]), isNull);
      expect(find([_budget()], date: DateTime(2026, 11, 30)), isNull);
    });
  });

  test('bộ lọc Vay/Nợ và Chuyển ví gồm cả hai chiều', () {
    for (final type in TransactionType.values) {
      final tx = _tx('x', type);
      expect(TransactionTypeFilter.all.matches(tx), isTrue);
      expect(TransactionTypeFilter.debt.matches(tx),
          type == TransactionType.debt || type == TransactionType.debtOut);
      expect(TransactionTypeFilter.transfer.matches(tx), type.isTransfer);
    }
  });

  test('tổng trong ngày tách riêng từng loại tiền', () {
    final totals = netByCurrency(
      [_tx('vnd', TransactionType.income), _tx('vnd'), _tx('usd'), _tx('usd')],
      (tx) => tx.categoryId!.toUpperCase(),
    );
    expect(totals, {'VND': 0, 'USD': -2});
  });

  test('trả nợ và cho vay là tiền ra', () {
    expect(TransactionType.debtOut.isOutgoing, isTrue);
    expect(TransactionType.debt.isOutgoing, isFalse);
  });
}
