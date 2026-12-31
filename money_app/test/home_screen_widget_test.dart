import 'dart:ui';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/home_screen_widget/home_screen_widget.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store implements WidgetStore {
  final List<Map<String, String?>> writes = [];
  @override
  Future<void> write(Map<String, String?> values) async => writes.add(values);
}

void main() {
  final now = DateTime(2026, 8, 20, 12);
  late AppDatabase db;
  late _Store store;
  late HomeScreenWidget widget;
  var locked = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.registerSingleton<MoneyFormatCubit>(
        MoneyFormatCubit(await SharedPreferences.getInstance()));
    locked = false;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = _Store();
    widget = HomeScreenWidget(
      FinanceService(FinanceLocalDataSourceImpl(db), db, clock: () => now),
      store,
      isLocked: () => locked,
      l10n: () => lookupAppLocalizations(const Locale('vi')),
      clock: () => now,
    );
  });

  tearDown(() async {
    await db.close();
    await sl.reset();
  });

  Future<void> wallet(String id, String currency, {bool isDefault = false}) =>
      db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: id, name: id, currency: Value(currency), isDefault: Value(isDefault)));

  var next = 0;
  Future<void> tx(String wallet, int type, int amount, DateTime date) =>
      db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
            transactionId: 't${next++}',
            walletId: wallet,
            description: 'x',
            amount: amount * 100,
            transactionType: type,
            transactionDate: date,
          ));

  test('chỉ tính tháng này, một loại tiền, không tính khoản tương lai', () async {
    await wallet('vnd', 'VND', isDefault: true);
    await wallet('usd', 'USD');
    await tx('vnd', 1, 9000, DateTime(2026, 8, 1));
    await tx('vnd', 2, 3000, DateTime(2026, 8, 5));
    await tx('usd', 2, 40, DateTime(2026, 8, 6));
    await tx('vnd', 2, 500, DateTime(2026, 8, 25));
    await tx('vnd', 2, 200, DateTime(2026, 7, 31, 23, 59));

    await widget.refresh();

    expect(store.writes.single, containsPair('month', 'Tháng 8/2026'));
    expect(store.writes.single, containsPair('expense', '3.000 đ'));
    expect(store.writes.single, containsPair('income', '9.000 đ'));
  });

  test('bật khoá app thì widget che số tiền', () async {
    await wallet('vnd', 'VND', isDefault: true);
    await tx('vnd', 2, 3000, DateTime(2026, 8, 5));
    locked = true;

    await widget.refresh();

    expect(store.writes.single['expense'], isNot(contains('3')));
    expect(store.writes.single['income'], isNot(contains('0')));
  });

  test('máy chưa có dữ liệu thì không ghi toàn số 0', () async {
    await widget.refresh();
    expect(store.writes, isEmpty);
  });

  test('đăng xuất giữa lúc đang tính thì số của tài khoản cũ không quay lại', () async {
    await wallet('vnd', 'VND', isDefault: true);
    final running = widget.refresh();
    await widget.clear();
    await running;

    expect(store.writes.single.values.every((v) => v == null), isTrue);
  });

  test('bấm nút trên widget thì mở form ghi giao dịch, bấm chỗ khác chỉ mở app', () {
    expect(HomeScreenWidget.routeOf(Uri.parse('moneyapp://add?homeWidget')), '/transactions/add');
    expect(HomeScreenWidget.routeOf(Uri.parse('moneyapp://home?homeWidget')), isNull);
    expect(HomeScreenWidget.routeOf(null), isNull);
  });
}
