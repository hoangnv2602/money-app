import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/exchange_rate/exchange_rate_service.dart';
import 'package:money_app/core/finance/debt_balance.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/event/domain/entities/event.dart';
import 'package:money_app/features/event/presentation/cubit/travel_mode_cubit.dart';
import 'package:money_app/features/quick_entry/presentation/quick_entry_sheet.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Wallets extends Fake implements WalletRepository {
  final List<Wallet> wallets;
  _Wallets(this.wallets);
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => wallets;
}

class _Categories extends Fake implements CategoryRepository {
  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => [
        Category(id: 'food', name: 'Ăn uống', icon: 'x', color: '#000000', type: 2, isSystem: true),
        Category(id: 'lend', name: 'Cho vay', icon: 'x', color: '#000000', type: 6, isSystem: true),
      ];
}

class _Transactions extends Fake implements TransactionRepository {
  final List<CreateTransactionRequest> created = [];
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getTransactions) return Future.value(<Transaction>[]);
    if (invocation.memberName == #createTransaction) {
      created.add(invocation.positionalArguments.first as CreateTransactionRequest);
      return Future<Transaction>.error(const AppException('đã nhận'));
    }
    return super.noSuchMethod(invocation);
  }
}

class _Rates extends Fake implements ExchangeRateService {
  Completer<double> next = Completer();
  final List<String> asked = [];
  @override
  Future<double> getRate(String from, String to) {
    asked.add('$from>$to');
    return next.future;
  }
}

class _Finance extends Fake implements FinanceService {
  @override
  Future<List<DebtBalance>> debts() async =>
      const [DebtBalance(name: 'Hùng', currency: 'VND', net: 100, walletId: 'VND')];
}

class _Travel extends Fake implements TravelModeCubit {
  final Event? trip;

  _Travel(this.trip);

  @override
  Future<Event?> activeEvent() async => trip;
}

void main() {
  late _Transactions transactions;
  late _Rates rates;

  Future<void> open(WidgetTester tester, List<Wallet> wallets, {Event? trip}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await initializeDateFormatting('vi');
    await sl.reset();
    transactions = _Transactions();
    rates = _Rates();
    sl
      ..registerSingleton<WalletRepository>(_Wallets(wallets))
      ..registerSingleton<CategoryRepository>(_Categories())
      ..registerSingleton<TransactionRepository>(transactions)
      ..registerSingleton<ExchangeRateService>(rates)
      ..registerSingleton<TravelModeCubit>(_Travel(trip))
      ..registerSingleton<FinanceService>(_Finance())
      ..registerSingleton(DateFormatCubit(prefs))
      ..registerSingleton(MoneyFormatCubit(prefs));
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: QuickEntrySheet()),
    ));
    await tester.pumpAndSettle();
  }

  Wallet wallet(String currency, {bool isDefault = false}) => Wallet(
      id: currency, customerId: 'c', name: 'Ví $currency', balance: 0, currency: currency, isDefault: isDefault);
  bool canSave(WidgetTester tester) =>
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed != null;

  testWidgets('bàn phím chiếm gần hết màn hình thì nút Lưu vẫn hiện trọn', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 380));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await open(tester, [wallet('VND', isDefault: true)]);
    await tester.enterText(find.byType(TextField), 'cà phê 35k');
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(ElevatedButton)).dy, lessThanOrEqualTo(380));
    expect(tester.takeException(), isNull);
  });

  testWidgets('có ví euro thì ghi vào ví euro, không hỏi tỉ giá', (tester) async {
    await open(tester, [wallet('VND', isDefault: true), wallet('EUR')]);
    await tester.enterText(find.byType(TextField), 'cà phê 40 €');
    await tester.pumpAndSettle();
    expect(find.text('Ví EUR'), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(rates.asked, isEmpty);
    expect(transactions.created.single.walletId, 'EUR');
    expect(transactions.created.single.amount, 40);
  });

  testWidgets('đang đi chuyến của ví dùng chung thì ghi vào ví đó và vào chuyến đi', (tester) async {
    const shared = Wallet(
        id: 'chung', customerId: 'an', name: 'Ví chung', balance: 0, currency: 'VND', sharePermission: 2);
    final trip = Event(
        id: 'trip', name: 'Đà Lạt', startDate: DateTime(2026, 12, 1), walletId: 'chung', ownerName: 'An');

    await open(tester, [wallet('VND', isDefault: true), shared], trip: trip);
    await tester.enterText(find.byType(TextField), 'ăn uống 40k');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    final created = transactions.created.single;
    expect((created.walletId, created.eventId), ('chung', 'trip'));
  });

  testWidgets('không có ví euro thì chờ tỉ giá rồi mới lưu được', (tester) async {
    await open(tester, [wallet('VND', isDefault: true)]);
    await tester.enterText(find.byType(TextField), 'cà phê 40 €');
    await tester.pump();
    expect(canSave(tester), isFalse);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(transactions.created, isEmpty);

    rates.next.complete(30000.4);
    await tester.pumpAndSettle();
    expect(find.textContaining('Quy đổi từ 40 EUR'), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(rates.asked, ['EUR>VND']);
    expect(transactions.created.single.amount, 1200016);
  });

  testWidgets('không lấy được tỉ giá thì không lưu được, thử lại thì được', (tester) async {
    await open(tester, [wallet('VND', isDefault: true)]);
    await tester.enterText(find.byType(TextField), 'cà phê 40 €');
    await tester.pump();
    rates.next.completeError(const AppException('Không lấy được tỉ giá'));
    await tester.pumpAndSettle();
    expect(find.text('Không lấy được tỉ giá'), findsOneWidget);
    expect(canSave(tester), isFalse);

    rates.next = Completer()..complete(30000);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(canSave(tester), isTrue);
  });

  testWidgets('tên gần giống người trong sổ nợ thì gợi ý, bấm mới đổi', (tester) async {
    await open(tester, [wallet('VND', isDefault: true)]);
    await tester.enterText(find.byType(TextField), 'cho Hung vay 200k');
    await tester.pumpAndSettle();
    expect(find.text('Hung'), findsOneWidget);

    await tester.tap(find.text('Dùng tên đã có trong sổ nợ: Hùng'));
    await tester.pumpAndSettle();
    expect(find.text('Hùng'), findsOneWidget);
    expect(find.textContaining('Dùng tên đã có'), findsNothing);

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(transactions.created.single.counterparty, 'Hùng');
  });
}
