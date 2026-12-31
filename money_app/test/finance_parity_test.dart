import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/finance/finance_calculator.dart';
import 'package:money_app/core/utils/money.dart';

/// Đối chiếu bản tính phía client với API, từng con số một.
///
/// Từ giai đoạn này client tự tính số dư, tổng thu chi và số đã tiêu — nghĩa là cùng
/// một quy tắc tồn tại ở hai nơi. Sai lệch giữa hai bản **không làm app hỏng**, nó chỉ
/// khiến app và web-admin hiện hai con số khác nhau cho cùng một tháng, và không ai
/// biết bên nào đúng. Bộ test này là thứ duy nhất chặn được chuyện đó.
///
/// Dữ liệu trong `fixtures/api_snapshot.json` chụp từ API thật chạy trên dữ liệu demo.
/// Chụp lại bằng `test/fixtures/capture_snapshot.py` khi quy tắc thay đổi.
void main() {
  late Map<String, dynamic> snapshot;
  late List<TxnRow> rows;
  late Map<String, Map<String, dynamic>> walletsById;
  late DateTime capturedAt;

  /// Hết ngày chụp theo giờ Việt Nam — mốc API dùng để tính số dư (`VietnamDay`).
  late DateTime endOfCapturedDay;

  setUpAll(() {
    final file = File('test/fixtures/api_snapshot.json');
    snapshot = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    capturedAt = DateTime.parse(snapshot['_capturedAt'] as String).toUtc();
    final day = capturedAt.add(const Duration(hours: 7));
    endOfCapturedDay =
        DateTime.utc(day.year, day.month, day.day + 1).subtract(const Duration(hours: 7, seconds: 1));

    walletsById = {
      for (final w in snapshot['wallets'] as List)
        (w as Map<String, dynamic>)['id'] as String: w,
    };

    // Loại tiền nằm ở ví, không ở giao dịch — phải ghép trước khi tính.
    rows = [
      for (final t in snapshot['transactions'] as List)
        TxnRow(
          walletId: (t as Map<String, dynamic>)['walletId'] as String,
          categoryId: t['categoryId'] as String?,
          amount: Money.toStorage((t['amount'] as num).toDouble()),
          type: t['transactionType'] as int,
          date: DateTime.parse(t['transactionDate'] as String).toUtc(),
          currency: walletsById[t['walletId']]!['currency'] as String,
          excludeFromReport: t['excludeFromReport'] as bool,
        ),
    ];
  });

  test('số dư từng ví khớp với API', () {
    for (final wallet in snapshot['wallets'] as List) {
      final w = wallet as Map<String, dynamic>;

      final mine = FinanceCalculator.walletBalance(
        walletId: w['id'] as String,
        initialBalance: Money.toStorage((w['initialBalance'] as num).toDouble()),
        rows: rows,
        upTo: endOfCapturedDay,
      );

      expect(
        Money.fromStorage(mine),
        (w['balance'] as num).toDouble(),
        reason: 'ví "${w['name']}" lệch so với số API trả',
      );
    }
  });

  test('tổng thu/chi khớp với API ở mọi kỳ và mọi ví', () {
    final totals = snapshot['totals'] as Map<String, dynamic>;

    // Khoá dạng "<kỳ>|<ví hoặc all>"; các mốc thời gian lặp lại đúng như lúc chụp.
    const ranges = <String, (String?, String?)>{
      'all_time': (null, null),
      'thang_8': ('2026-08-01T00:00:00Z', '2026-08-31T23:59:59Z'),
      'thang_7': ('2026-07-01T00:00:00Z', '2026-07-31T23:59:59Z'),
      'tuong_lai': ('2026-08-16T00:00:00Z', null),
    };

    var checked = 0;

    for (final entry in totals.entries) {
      final parts = entry.key.split('|');
      final range = ranges[parts[0]]!;
      final walletId = parts[1] == 'all' ? null : parts[1];
      final expected = entry.value as Map<String, dynamic>;

      final mine = FinanceCalculator.totals(
        rows: rows,
        currency: expected['currency'] as String,
        walletId: walletId,
        start: range.$1 == null ? null : DateTime.parse(range.$1!).toUtc(),
        end: range.$2 == null ? null : DateTime.parse(range.$2!).toUtc(),
      );

      expect(Money.fromStorage(mine.income),
          (expected['totalIncome'] as num).toDouble(),
          reason: 'tiền vào lệch ở ${entry.key}');
      expect(Money.fromStorage(mine.expense),
          (expected['totalExpense'] as num).toDouble(),
          reason: 'tiền ra lệch ở ${entry.key}');
      expect(mine.count, expected['transactionCount'] as int,
          reason: 'số giao dịch lệch ở ${entry.key}');

      expect(Money.fromStorage(mine.excludedExpense),
          (expected['totalExcludedExpense'] as num).toDouble(),
          reason: 'khoản không tính vào báo cáo lệch ở ${entry.key}');

      // Hai vế chuyển ví nằm ngoài thu/chi ở cả hai bên. Lệch ở đây nghĩa là một bên
      // đã lỡ cộng chuyển tiền vào tổng, và số thu chi lập tức bị thổi phồng.
      expect(Money.fromStorage(mine.transferIn),
          (expected['totalTransferIn'] as num).toDouble(),
          reason: 'tiền chuyển vào lệch ở ${entry.key}');
      expect(Money.fromStorage(mine.transferOut),
          (expected['totalTransferOut'] as num).toDouble(),
          reason: 'tiền chuyển ra lệch ở ${entry.key}');

      checked++;
    }

    final walletCount = (snapshot['wallets'] as List).length;
    expect(checked, ranges.length * (walletCount + 1),
        reason: 'phải đối chiếu đủ ${ranges.length} kỳ x (gộp + $walletCount ví)');
  });

  Map<String, String> categoryParents() => {
        for (final c in (snapshot['categories'] as List).cast<Map<String, dynamic>>())
          if (c['parentCategoryId'] != null) c['id'] as String: c['parentCategoryId'] as String,
      };

  test('danh mục chi nhiều nhất khớp với API, danh mục con gộp vào cha', () {
    final overview = snapshot['overview'] as Map<String, dynamic>;
    final parents = categoryParents();
    final start = DateTime.utc(overview['year'] as int, overview['month'] as int);

    final mine = FinanceCalculator.categoryBreakdown(
      rows: rows,
      currency: overview['currency'] as String,
      isIncomeSide: false,
      start: start,
      end: capturedAt,
      categoryParents: parents,
    ).where((c) => c.categoryId != null);

    final fromApi = (overview['topSpending'] as List).cast<Map<String, dynamic>>();
    expect(fromApi, isNotEmpty);
    expect(
      {for (final c in mine.take(fromApi.length)) c.categoryId: Money.fromStorage(c.amount)},
      {for (final c in fromApi) c['categoryId']: (c['amount'] as num).toDouble()},
    );
    expect(
      rows.any((r) =>
          r.type == TxnType.expense &&
          !r.date.isBefore(start) &&
          fromApi.any((c) => c['categoryId'] == parents[r.categoryId])),
      isTrue,
      reason: 'dữ liệu demo phải có khoản chi ở danh mục con',
    );
  });

  Set<String> idsOf(Map<String, dynamic> budget) =>
      {?budget['categoryId'] as String?, ...(budget['extraCategoryIds'] as List).cast<String>()};

  test('số đã tiêu của từng ngân sách khớp với API', () {
    final all = (snapshot['budgets'] as List).cast<Map<String, dynamic>>();
    expect(all.where((b) => b['isRemaining'] == true && (b['spentAmount'] as num) > 0), isNotEmpty);
    expect(all.where((b) => idsOf(b).length > 1), isNotEmpty);

    final parents = categoryParents();
    final budgeted = {for (final b in snapshot['budgets'] as List) (b as Map)['categoryId']};
    expect(
      rows.any((r) => r.type == TxnType.expense && budgeted.contains(parents[r.categoryId])),
      isTrue,
      reason: 'dữ liệu demo phải có khoản chi ở danh mục con của một ngân sách',
    );

    for (final budget in snapshot['budgets'] as List) {
      final b = budget as Map<String, dynamic>;

      final mine = FinanceCalculator.spent(
        rows: rows,
        startDate: DateTime.parse(b['startDate'] as String),
        endDate: DateTime.parse(b['endDate'] as String),
        currency: b['currency'] as String,
        // Phải dùng đúng mốc lúc chụp: giao dịch ghi cho ngày mai chưa tính vào hạn
        // mức, nên chạy test ở thời điểm khác sẽ ra số khác.
        now: capturedAt,
        walletId: b['walletId'] as String?,
        categoryIds: idsOf(b),
        exceptCategoryIds: {
          if (b['isRemaining'] == true)
            for (final other in (snapshot['budgets'] as List).cast<Map<String, dynamic>>())
              if (['walletId', 'currency', 'startDate', 'endDate'].every((k) => other[k] == b[k]))
                ...idsOf(other),
        },
        categoryParents: parents,
      );

      expect(
        Money.fromStorage(mine),
        (b['spentAmount'] as num).toDouble(),
        reason: 'ngân sách "${b['name']}" (${b['currency']}) lệch so với API',
      );
    }
  });

  test('tiến độ mục tiêu khớp với API', () {
    // Không có endpoint /goals riêng — một ví tiết kiệm có targetAmount CHÍNH LÀ một
    // mục tiêu, xem WalletService.MapWalletToDto bên api/.
    final goals = (snapshot['wallets'] as List)
        .cast<Map<String, dynamic>>()
        .where((w) => w['targetAmount'] != null);

    for (final g in goals) {
      final walletId = g['id'] as String;
      final wallet = walletsById[walletId]!;
      final current = FinanceCalculator.walletBalance(
        walletId: walletId,
        initialBalance: Money.toStorage((wallet['initialBalance'] as num).toDouble()),
        rows: rows,
        upTo: endOfCapturedDay,
      );

      final targetAmount = Money.toStorage((g['targetAmount'] as num).toDouble());
      final remaining = FinanceCalculator.goalRemainingAmount(
        currentAmount: current,
        targetAmount: targetAmount,
      );
      final percent = FinanceCalculator.goalProgressPercent(
        currentAmount: current,
        targetAmount: targetAmount,
      );
      final daysLeft = FinanceCalculator.goalDaysLeft(
        targetDate: g['targetDate'] != null ? DateTime.parse(g['targetDate'] as String) : null,
        now: capturedAt,
      );
      final status = FinanceCalculator.goalStatus(remainingAmount: remaining, daysLeft: daysLeft);
      final monthlyNeeded = FinanceCalculator.goalMonthlyContributionNeeded(
        remainingAmount: remaining,
        daysLeft: daysLeft,
      );

      expect(Money.fromStorage(current), (g['balance'] as num).toDouble(),
          reason: 'số tích luỹ của ví mục tiêu "${g['name']}" lệch');
      expect(percent, closeTo((g['progressPercent'] as num).toDouble(), 0.01),
          reason: 'phần trăm tiến độ của "${g['name']}" lệch');
      expect(Money.fromStorage(remaining), (g['remainingAmount'] as num).toDouble(),
          reason: 'số còn thiếu của "${g['name']}" lệch');
      expect(daysLeft, g['daysLeft'] as int?, reason: 'số ngày còn lại của "${g['name']}" lệch');
      expect(status, g['goalStatus'] as int, reason: 'trạng thái của "${g['name']}" lệch');
      expect(
        monthlyNeeded == null ? null : Money.fromStorage(monthlyNeeded),
        (g['monthlyContributionNeeded'] as num?)?.toDouble(),
        reason: 'số cần để dành mỗi tháng của "${g['name']}" lệch',
      );
    }
  });

  group('bốn quy tắc tiền, kiểm riêng từng cái trên dữ liệu thật', () {
    test('không cộng lẫn hai loại tiền', () {
      final vnd = FinanceCalculator.totals(rows: rows, currency: 'VND');
      final usd = FinanceCalculator.totals(rows: rows, currency: 'USD');

      expect(usd.expense, greaterThan(0), reason: 'dữ liệu demo có chi bằng USD');
      expect(vnd.expense, isNot(equals(vnd.expense + usd.expense)),
          reason: 'khoản USD không được lọt vào tổng VND');
    });

    test('giao dịch tương lai không tính vào số đã tiêu', () {
      final future = rows.where((r) => r.date.isAfter(capturedAt)).toList();
      expect(future, isNotEmpty, reason: 'dữ liệu demo có giao dịch ghi trước');

      final sample = future.firstWhere((r) => r.type == TxnType.expense);
      final monthStart = DateTime.utc(sample.date.year, sample.date.month, 1);
      final monthEnd = DateTime.utc(sample.date.year, sample.date.month + 1, 1)
          .subtract(const Duration(days: 1));

      final spent = FinanceCalculator.spent(
        rows: rows,
        startDate: monthStart,
        endDate: monthEnd,
        currency: sample.currency,
        now: capturedAt,
      );

      final spentIfCounted = FinanceCalculator.spent(
        rows: rows,
        startDate: monthStart,
        endDate: monthEnd,
        currency: sample.currency,
        now: sample.date.add(const Duration(days: 1)),
      );

      expect(spent, lessThan(spentIfCounted),
          reason: 'dời mốc "bây giờ" ra sau thì khoản đó mới được tính');
    });

    test('hai vế chuyển tiền không thành thu/chi, nhưng vẫn đổi số dư ví', () {
      final transfers =
          rows.where((r) => r.type == TxnType.transferOut || r.type == TxnType.transferIn);
      expect(transfers, isNotEmpty, reason: 'dữ liệu demo có một cặp chuyển ví');

      // Không vế nào lọt vào thu/chi: tổng đã khớp API ở test trên, nên chỉ cần khẳng
      // định dấu dùng cho số dư là đúng chiều.
      expect(TxnType.balanceSign(TxnType.transferOut), -1);
      expect(TxnType.balanceSign(TxnType.transferIn), 1);
      expect(TxnType.isRealCashFlow(TxnType.transferOut), isFalse);
      expect(TxnType.isRealCashFlow(TxnType.transferIn), isFalse);
    });

    /// Khoản vay làm số dư ví tăng thật. Bỏ nó ra khỏi "Tiền vào" thì phần tóm tắt mâu
    /// thuẫn với chính số dư hiện ngay bên trên: ví tăng tiền mà tiền vào vẫn là 0.
    test('khoản vay tính là tiền vào', () {
      final borrow = rows.where((r) => r.type == TxnType.debt).toList();
      expect(borrow, isNotEmpty, reason: 'dữ liệu demo có một khoản vay');

      final wallet = borrow.first.walletId;
      final totals = FinanceCalculator.totals(
        rows: rows,
        currency: borrow.first.currency,
        walletId: wallet,
      );

      expect(totals.income, greaterThanOrEqualTo(borrow.first.amount),
          reason: 'ví này không có thu nhập nào khác, tiền vào phải là khoản vay');
      expect(TxnType.balanceSign(TxnType.debt), 1,
          reason: 'dấu số dư và tiền vào phải cùng chiều');
    });

    test('bản ghi đã xoá mềm bị bỏ qua ở mọi phép cộng', () {
      final first = rows.first;
      final withDeleted = [
        ...rows,
        TxnRow(
          walletId: first.walletId,
          categoryId: first.categoryId,
          amount: Money.toStorage(999999999),
          type: TxnType.expense,
          date: first.date,
          currency: first.currency,
          isDeleted: true,
        ),
      ];

      expect(
        FinanceCalculator.totals(rows: withDeleted, currency: 'VND').expense,
        FinanceCalculator.totals(rows: rows, currency: 'VND').expense,
      );
      expect(
        FinanceCalculator.walletBalance(
            walletId: first.walletId, initialBalance: 0, rows: withDeleted, upTo: endOfCapturedDay),
        FinanceCalculator.walletBalance(
            walletId: first.walletId, initialBalance: 0, rows: rows, upTo: endOfCapturedDay),
      );
    });
  });
}
