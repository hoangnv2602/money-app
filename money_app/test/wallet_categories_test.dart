import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/category/domain/services/category_merge.dart';
import 'package:money_app/features/category/domain/services/category_sort.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'package:money_app/features/wallet/domain/services/wallet_categories.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_categories_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

Category _category(String id, {String? parent, int type = 2, bool isActive = true}) => Category(
      id: id,
      name: id,
      icon: 'star',
      color: '#2563EB',
      type: type,
      parentCategoryId: parent,
      isActive: isActive,
    );

final _food = _category('Ăn uống');
final _coffee = _category('Cà phê', parent: 'Ăn uống');
final _market = _category('Đi chợ', parent: 'Ăn uống');
final _travel = _category('Đi lại');
final _salary = _category('Lương', type: 1);
final _all = [_food, _coffee, _market, _travel, _salary];

Transaction _tx(String categoryId) => Transaction(
      id: '$categoryId-${DateTime.now().microsecondsSinceEpoch}',
      walletId: 'w',
      categoryId: categoryId,
      description: '',
      amount: 1,
      type: TransactionType.expense,
      transactionDate: DateTime(2026, 12),
      createdAt: DateTime(2026, 12),
    );

Budget _budget(String id, String categoryId, int month, {String currency = 'VND'}) => Budget.fromJson({
      'id': id,
      'customerId': 'c',
      'name': id,
      'categoryId': categoryId,
      'amount': 1,
      'spentAmount': 0,
      'currency': currency,
      'periodType': 2,
      'startDate': DateTime.utc(2026, month).toIso8601String(),
      'endDate': DateTime.utc(2026, month + 1, 0).toIso8601String(),
      'createdAt': DateTime.utc(2026).toIso8601String(),
    });

class _Categories implements CategoryRepository {
  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => _all;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Wallets implements WalletRepository {
  final List<List<String>?> sent = [];
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    sent.add(request.hiddenCategoryIds);
    return request.applyTo(_wallet);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _wallet = Wallet(id: 'w', customerId: 'c', name: 'Tiền mặt', balance: 0);

void main() {
  test('bật con thì bật cha, tắt cha thì tắt con', () {
    List<String> toggle(List<String> hidden, Category c, bool isOn) =>
        CategoryVisibility.toggle(hidden, _all, c, isOn: isOn);

    expect(toggle([], _food, false), unorderedEquals(['Ăn uống', 'Cà phê', 'Đi chợ']));
    expect(toggle(['Ăn uống', 'Cà phê', 'Đi chợ'], _coffee, true), ['Đi chợ']);
    expect(toggle([], _coffee, false), ['Cà phê']);
  });

  test('danh mục của giao dịch đang sửa không biến mất dù đã tắt', () {
    const wallet = Wallet(
        id: 'w', customerId: 'c', name: '', balance: 0, hiddenCategoryIds: ['Cà phê', 'Đi lại']);
    expect(_all.usableIn(wallet).map((c) => c.id), ['Ăn uống', 'Đi chợ', 'Lương']);
    expect(_all.usableIn(wallet, keep: 'Cà phê'), contains(_coffee));
    expect(_all.usableIn(null), _all);
  });

  testWidgets('gạt nhanh nhiều công tắc: gửi lần lượt, bản cuối là bản đúng', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(sl.reset);
    final wallets = _Wallets();
    sl.registerSingleton<WalletRepository>(wallets);
    sl.registerSingleton<CategoryRepository>(_Categories());

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: WalletCategoriesPage(wallet: _wallet),
    ));
    await tester.pumpAndSettle();

    for (final name in ['Đi lại', 'Ăn uống', 'Cà phê']) {
      await tester.tap(find.text(name));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(wallets.sent, hasLength(2));
    expect(wallets.sent.last, unorderedEquals(['Đi lại', 'Đi chợ']));
  });

  group('gộp danh mục', () {
    test('chỉ gộp vào danh mục cùng loại, và không tạo ra ba cấp', () {
      List<String> targets(Category c) =>
          CategoryMerge.targetsFor(c, _all).map((c) => c.id).toList();
      expect(targets(_food), ['Đi lại']);
      expect(targets(_travel), ['Ăn uống', 'Cà phê', 'Đi chợ']);
      expect(targets(_salary), isEmpty);
    });

    test('đếm đúng những gì sẽ chuyển và ngân sách nào bị bỏ', () {
      final merge = CategoryMerge.preview(
        source: _food,
        target: _travel,
        categories: _all,
        transactions: [_tx('Ăn uống'), _tx('Ăn uống'), _tx('Cà phê')],
        budgets: [
          _budget('trùng', 'Ăn uống', 11),
          _budget('khác tháng', 'Ăn uống', 12),
          _budget('khác tiền', 'Ăn uống', 11, currency: 'USD'),
          _budget('đích', 'Đi lại', 11),
        ],
      );
      expect(merge.transactions, 2);
      expect(merge.children, 2);
      expect(merge.budgetsMoved, 2);
      expect(merge.budgetsDropped, 1);
    });
  });

  test('hay dùng nhất: danh mục cha tính cả con, bằng nhau thì giữ thứ tự tên', () {
    final usage = CategoryUsage.of(
        [_tx('Đi lại'), _tx('Đi lại'), _tx('Đi chợ'), _tx('Đi chợ'), _tx('Cà phê')], _all);
    expect(usage.sort([_food, _travel, _salary], byFamily: true), [_food, _travel, _salary]);
    expect(usage.sort([_salary, _travel, _food], byFamily: true), [_food, _travel, _salary]);
    expect(usage.sort([_coffee, _market], byFamily: false), [_market, _coffee]);
  });
}
