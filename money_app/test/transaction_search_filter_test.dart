import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_group.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_search_filter.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_type_filter.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_calendar_page.dart';
import 'package:money_app/features/transaction/presentation/widgets/duplicate_sheet.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';

Transaction _tx({
  String wallet = 'w1',
  String? category = 'an-uong',
  double amount = 50000,
  TransactionType type = TransactionType.expense,
  DateTime? date,
  String? note,
}) =>
    Transaction(
      id: '$wallet$category$amount$date',
      walletId: wallet,
      categoryId: category,
      categoryName: 'Ăn uống',
      description: 'Ăn uống',
      note: note,
      amount: amount,
      type: type,
      transactionDate: date ?? DateTime(2026, 12, 15, 23, 30),
      createdAt: DateTime(2026),
    );

void main() {
  group('điều kiện tìm', () {
    test('không đặt gì thì lấy hết', () {
      expect(const TransactionSearchFilter().matches(_tx()), isTrue);
    });

    test('gõ không dấu ra chữ có dấu, gõ có dấu thì phải đúng dấu', () {
      final tx = _tx(note: 'Bún bò Huế');
      expect(const TransactionSearchFilter(keyword: 'bun bo').matches(tx), isTrue);
      expect(const TransactionSearchFilter(keyword: 'BÚN').matches(tx), isTrue);
      expect(const TransactionSearchFilter(keyword: 'bụn').matches(tx), isFalse);
    });

    test('khoảng tiền tính cả hai đầu', () {
      const filter = TransactionSearchFilter(minAmount: 50000, maxAmount: 60000);
      expect(filter.matches(_tx(amount: 50000)), isTrue);
      expect(filter.matches(_tx(amount: 60000)), isTrue);
      expect(filter.matches(_tx(amount: 49999)), isFalse);
      expect(filter.matches(_tx(amount: 60001)), isFalse);
    });

    test('ngày cuối tính trọn tới 23:59', () {
      final filter = TransactionSearchFilter(from: DateTime(2026, 12, 15), to: DateTime(2026, 12, 15));
      expect(filter.matches(_tx()), isTrue);
      expect(filter.matches(_tx(date: DateTime(2026, 12, 16))), isFalse);
      expect(filter.matches(_tx(date: DateTime(2026, 12, 14, 23, 59))), isFalse);
    });

    test('ví, danh mục, loại phải cùng khớp', () {
      const filter = TransactionSearchFilter(
        wallet: Wallet(id: 'w1', customerId: 'c', name: 'Ví', balance: 0),
        categoryIds: {'an-uong', 'ca-phe'},
        type: TransactionTypeFilter.expense,
      );
      expect(filter.matches(_tx()), isTrue);
      expect(filter.matches(_tx(category: 'ca-phe')), isTrue);
      expect(filter.matches(_tx(wallet: 'w2')), isFalse);
      expect(filter.matches(_tx(category: 'di-lai')), isFalse);
      expect(filter.matches(_tx(category: null, type: TransactionType.transferOut)), isFalse);
    });
  });

  test('xem theo danh mục không cộng hai loại tiền vào một nhóm', () {
    final groups = TransactionGroup.byCategory(
      [
        _tx(wallet: 'usd', amount: 40),
        _tx(amount: 50000),
        _tx(amount: 20000),
        _tx(category: 'luong', amount: 900000, type: TransactionType.income),
        _tx(category: null, amount: 5, type: TransactionType.transferOut),
        _tx(category: null, amount: 5, type: TransactionType.transferIn),
      ],
      (tx) => tx.walletId == 'usd' ? 'USD' : 'VND',
      primaryCurrency: 'VND',
    );

    expect(
      [for (final g in groups) (g.currency, g.net)],
      [('VND', 900000), ('VND', -70000), ('VND', -5), ('VND', 5), ('USD', -40)],
    );
  });

  test('số dư cuối ngày khớp số dư cuối kỳ, bỏ ví khác loại tiền và ví được chia sẻ', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final finance = FinanceService(FinanceLocalDataSourceImpl(db), db);

    Future<void> wallet(String id, {String currency = 'VND', int? share}) =>
        db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
              walletId: id,
              name: id,
              currency: Value(currency),
              initialBalance: Value(Money.toStorage(100000)),
              sharePermission: Value(share),
            ));
    await wallet('w1');
    await wallet('w2');
    await wallet('usd', currency: 'USD');
    await wallet('shared', share: 2);

    var id = 0;
    Future<void> transaction(String wallet, int type, double amount, DateTime date) =>
        db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
              transactionId: 't${id++}',
              walletId: wallet,
              description: '',
              amount: Money.toStorage(amount),
              transactionType: type,
              transactionDate: date,
            ));
    await transaction('w1', 2, 30000, DateTime(2026, 12, 1, 23, 59));
    await transaction('w1', 4, 10000, DateTime(2026, 12, 3));
    await transaction('w2', 5, 10000, DateTime(2026, 12, 3));
    await transaction('w1', 1, 5000, DateTime(2026, 12, 3, 8));
    await transaction('usd', 2, 40, DateTime(2026, 12, 3));
    await transaction('shared', 2, 7000, DateTime(2026, 12, 3));

    for (final walletId in [null, 'w1', 'w2']) {
      final history = await finance.balanceHistory(currency: 'VND', walletId: walletId);
      for (var day = 30; day <= 35; day++) {
        final date = DateTime(2026, 11, day);
        final (_, closing) = await finance.periodBalance(
          currency: 'VND',
          walletId: walletId,
          end: DateTime(date.year, date.month, date.day, 23, 59, 59),
        );
        expect(Money.fromStorage(history.endOf(date)), closing, reason: '$walletId $date');
      }
    }
    final all = await finance.balanceHistory(currency: 'VND');
    expect(Money.fromStorage(all.endOf(DateTime(2026, 12, 3))), 175000);
  });

  test('sao chép sang hôm nay thì lấy giờ hiện tại, ngày khác giữ giờ cũ', () {
    final now = DateTime(2026, 12, 31, 9);
    final source = DateTime(2026, 12, 1, 20, 15);
    expect(duplicateDate(DateTime(2026, 12, 31), source, now), now);
    expect(duplicateDate(DateTime(2026, 12, 20), source, now), DateTime(2026, 12, 20, 20, 15));
  });

  test('số tiền viết tắt trên ô lịch', () {
    expect(compactAmount(-45000, 'vi'), '-45k');
    expect(compactAmount(1250000, 'vi'), '+1,3tr');
    expect(compactAmount(-2000000000, 'vi'), '-2tỷ');
    expect(compactAmount(40, 'en'), '+40');
    expect(compactAmount(0, 'vi'), '0');
  });
}
