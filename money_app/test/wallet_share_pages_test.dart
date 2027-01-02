import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/features/category/domain/services/category_sort.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/features/auth/domain/entities/email_verification.dart';
import 'package:money_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:money_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/home/domain/entities/home_overview.dart';
import 'package:money_app/features/home/domain/repositories/home_repository.dart';
import 'package:money_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/add_transaction_page.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_detail_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_detail_page.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_overview_page.dart';
import 'package:money_app/features/wallet_share/domain/entities/wallet_invitation.dart';
import 'package:money_app/features/wallet_share/domain/entities/wallet_share.dart';
import 'package:money_app/features/wallet_share/domain/repositories/wallet_share_repository.dart';
import 'package:money_app/features/wallet_share/domain/requests/create_wallet_share_request.dart';
import 'package:money_app/features/wallet_share/domain/requests/update_wallet_share_request.dart';
import 'package:money_app/features/wallet_share/presentation/cubit/wallet_invitation_cubit.dart';
import 'package:money_app/features/wallet_share/presentation/pages/wallet_invitation_list_page.dart';
import 'package:money_app/features/wallet_share/presentation/pages/wallet_share_page.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/no_photos.dart';

const _notVerified = AppException('Hãy xác minh email.', code: 'EMAIL_NOT_VERIFIED');

/// Nhập mã nào cũng đúng, và từ lúc đó server thôi từ chối.
class _Auth implements AuthRepository {
  final _Shares shares;
  _Auth(this.shares);

  @override
  Future<EmailVerification> sendEmailVerification() async =>
      const EmailVerification(email: 'toi@vidu.test');
  @override
  Future<void> confirmEmail(String code) async => shares.failure = null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _enterCode(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), '123456');
  await tester.pump();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Xác minh'));
  await tester.pumpAndSettle();
}

class _Shares implements WalletShareRepository {
  List<WalletShare> shares = [];
  List<WalletInvitation> invitations = [];
  final List<String> calls = [];
  Object? failure;

  Future<void> _do(String call) async {
    if (failure case final error?) throw error;
    calls.add(call);
  }

  @override
  Future<List<WalletShare>> getShares(String walletId) async => List.of(shares);
  @override
  Future<void> invite(String walletId, CreateWalletShareRequest request) async {
    await _do('invite ${request.toJson()}');
    shares.add(WalletShare(
        id: 's${shares.length}',
        email: request.email,
        permission: request.permission,
        isAccepted: false));
  }

  @override
  Future<void> updatePermission(String shareId, UpdateWalletShareRequest request) =>
      _do('permission $shareId ${request.permission.value}');
  @override
  Future<void> removeShare(String shareId) => _do('remove $shareId');
  @override
  Future<List<WalletInvitation>> getInvitations() async {
    if (failure case final error?) throw error;
    return List.of(invitations);
  }

  @override
  Future<void> accept(String invitationId) => _do('accept $invitationId');
  @override
  Future<void> decline(String invitationId) => _do('decline $invitationId');
  @override
  Future<void> leave(String walletId) => _do('leave $walletId');
}

const _mine = Wallet(id: 'w1', customerId: 'toi', name: 'Tiền mặt', balance: 500000, isDefault: true);
const _viewOnly = Wallet(
    id: 'w2', customerId: 'lan', name: 'Quỹ xem', balance: 1, sharePermission: 1, ownerName: 'Lan');
const _writable = Wallet(
    id: 'w3', customerId: 'lan', name: 'Quỹ chung', balance: 1, sharePermission: 2, ownerName: 'Lan');

class _Wallets implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async =>
      const [_mine, _viewOnly, _writable];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Categories implements CategoryRepository {
  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => const [
        Category(id: 'c1', name: 'Ăn uống', icon: 'restaurant', color: '#FF6B6B'),
        Category(id: 'c2', name: 'Riêng của mình', icon: 'star', color: '#FF6B6B', isSystem: false),
        Category(
            id: 'c3',
            name: 'Riêng của Lan',
            icon: 'star',
            color: '#FF6B6B',
            isSystem: false,
            ownerId: 'lan'),
      ];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Transactions implements TransactionRepository {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async =>
      const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Home implements HomeRepository {
  double balance = 500000;

  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async => HomeOverview(
        month: 8,
        year: 2026,
        currency: 'VND',
        totalIncome: 0,
        totalExpense: 0,
        netAmount: 0,
        balances: [CurrencyTotal(currency: 'VND', total: balance, walletCount: 1)],
      );
}

class _Budgets implements BudgetRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _Shares shares;

  setUpAll(() async {
    await initializeDateFormatting('vi');
    // Font mặc định của test rộng gấp đôi chữ thật, màn 320 nào cũng tràn.
    final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final loader = FontLoader('Roboto');
    for (final name in ['Regular', 'Medium', 'Bold']) {
      loader.addFont(
          Future.value(ByteData.sublistView(File('$fonts/Roboto-$name.ttf').readAsBytesSync())));
    }
    await loader.load();
  });

  setUp(() async {
    registerNoPhotos();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    shares = _Shares();
    sl
      ..registerSingleton<WalletShareRepository>(shares)
      ..registerLazySingleton<WalletInvitationCubit>(() => WalletInvitationCubit(shares))
      ..registerSingleton<WalletRepository>(_Wallets())
      ..registerSingleton<CategoryRepository>(_Categories())
      ..registerSingleton<TransactionRepository>(_Transactions())
      ..registerSingleton<BudgetRepository>(_Budgets())
      ..registerSingleton<FinanceService>(FinanceService(FinanceLocalDataSourceImpl(db), db))
      ..registerFactory<WalletCubit>(() => WalletCubit(_Wallets()))
      ..registerFactory<TransactionCubit>(() => TransactionCubit(_Transactions()))
      ..registerSingleton<CategorySortStore>(CategorySortStore(prefs))
      ..registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(prefs))
      ..registerSingleton<WeekStartCubit>(WeekStartCubit(prefs))
      ..registerSingleton<DateFormatCubit>(DateFormatCubit(prefs));
  });

  tearDown(() => sl.reset());

  /// Màn hẹp nhất còn hỗ trợ: tràn hàng là test hỏng luôn.
  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(320, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Roboto'),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ));
    await tester.pumpAndSettle();
  }

  group('chủ ví', () {
    testWidgets('chưa chia sẻ với ai thì gợi ý mời, mời xong thấy ngay trong danh sách',
        (tester) async {
      await open(tester, const WalletSharePage(wallet: _mine));
      expect(find.text('Chưa chia sẻ ví này với ai'), findsOneWidget);

      await tester.tap(find.text('Mời bằng email'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' lan@vidu.test ');
      await tester.tap(find.text('Được ghi giao dịch'));
      await tester.pump();
      await tester.tap(find.text('Gửi lời mời'));
      await tester.pumpAndSettle();

      expect(shares.calls, ['invite {email: lan@vidu.test, permission: 2}']);
      expect(find.textContaining('Đang chờ đồng ý'), findsOneWidget);
    });

    testWidgets('mặc định là chỉ xem, server từ chối thì giữ form và nói lý do', (tester) async {
      await open(tester, const WalletSharePage(wallet: _mine));
      await tester.tap(find.text('Mời bằng email'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'lan@vidu.test');
      await tester.pump();

      shares.failure = const AppException('Đã mời người này rồi.');
      await tester.tap(find.text('Gửi lời mời'));
      await tester.pumpAndSettle();
      expect(find.text('Đã mời người này rồi.'), findsOneWidget);

      shares.failure = null;
      await tester.tap(find.text('Gửi lời mời'));
      await tester.pumpAndSettle();
      expect(shares.calls.single, contains('permission: 1'));
    });

    testWidgets('chưa xác minh email thì nhập mã xong là lời mời đi luôn', (tester) async {
      sl.registerSingleton<AuthRepository>(_Auth(shares));
      await open(tester, const WalletSharePage(wallet: _mine));
      await tester.tap(find.text('Mời bằng email'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'lan@vidu.test');
      await tester.pump();

      shares.failure = _notVerified;
      await tester.tap(find.text('Gửi lời mời'));
      await tester.pumpAndSettle();
      expect(shares.calls, isEmpty);

      await _enterCode(tester);
      expect(shares.calls.single, contains('lan@vidu.test'));
      expect(find.textContaining('Đang chờ đồng ý'), findsOneWidget);
    });

    testWidgets('gỡ người phải hỏi lại', (tester) async {
      shares.shares = const [
        WalletShare(
            id: 's1',
            email: 'mot.dia.chi.email.rat.dai.de.thu@vidu.test',
            name: 'Lan',
            permission: WalletSharePermission.view,
            isAccepted: true),
      ];
      await open(tester, const WalletSharePage(wallet: _mine));

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gỡ khỏi ví'));
      await tester.pumpAndSettle();
      expect(shares.calls, isEmpty);
      expect(find.textContaining('Lan sẽ không còn thấy ví này'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Gỡ khỏi ví'));
      await tester.pumpAndSettle();
      expect(shares.calls, ['remove s1']);
    });
  });

  group('người được mời', () {
    const invitation = WalletInvitation(
      id: 'i1',
      walletName: 'Quỹ chung',
      ownerName: 'Lan',
      ownerEmail: 'lan@vidu.test',
      permission: WalletSharePermission.write,
    );

    testWidgets('đồng ý thì lời mời biến mất', (tester) async {
      shares.invitations = [invitation];
      await open(tester, const WalletInvitationListPage());
      expect(find.text('Lan (lan@vidu.test) mời bạn'), findsOneWidget);

      await tester.tap(find.text('Đồng ý'));
      await tester.pumpAndSettle();

      expect(shares.calls, ['accept i1']);
      expect(find.text('Không có lời mời nào'), findsOneWidget);
    });

    testWidgets('chưa xác minh email thì mời xác minh, xong là thấy lời mời', (tester) async {
      sl.registerSingleton<AuthRepository>(_Auth(shares));
      shares
        ..invitations = [invitation]
        ..failure = _notVerified;
      await open(tester, const WalletInvitationListPage());
      expect(find.text('Xác minh email để xem lời mời'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Xác minh email'));
      await tester.pumpAndSettle();
      await _enterCode(tester);

      expect(find.text('Quỹ chung'), findsOneWidget);
    });

    testWidgets('trả lời hỏng thì lời mời còn nguyên và có báo lỗi', (tester) async {
      shares.invitations = [invitation];
      await open(tester, const WalletInvitationListPage());

      shares.failure = const AppException('Lời mời không còn hiệu lực.');
      await tester.tap(find.text('Từ chối'));
      await tester.pumpAndSettle();

      expect(find.text('Lời mời không còn hiệu lực.'), findsOneWidget);
      expect(find.text('Quỹ chung'), findsOneWidget);
    });

    testWidgets('không tải được thì có nút thử lại', (tester) async {
      shares.failure = const AppException('Mất mạng');
      await open(tester, const WalletInvitationListPage());
      expect(find.text('Mất mạng'), findsOneWidget);

      shares.failure = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Không có lời mời nào'), findsOneWidget);
    });
  });

  testWidgets('ví được chia sẻ nằm riêng một nhóm, kèm tên chủ ví', (tester) async {
    final home = HomeCubit(_Home());
    addTearDown(home.close);
    await open(tester, WalletOverviewPage(homeCubit: home));

    expect(find.text('Ví được chia sẻ với bạn'), findsOneWidget);
    expect(find.text('Của Lan'), findsNWidgets(2));

    // Bấm vào khoảng trống giữa tên và số tiền cũng phải mở được ví.
    await tester.tapAt(Offset(190, tester.getCenter(find.text('Quỹ xem')).dy));
    await tester.pumpAndSettle();
    expect(find.byType(WalletDetailPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Chế độ sửa chỉ bật tắt được ví của mình.
    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsOneWidget);
  });

  testWidgets('Tổng cộng đổi theo khi ví đổi lúc màn đang mở, chưa có số thì không hiện 0 đ',
      (tester) async {
    final changes = StreamController<void>.broadcast();
    final repository = _Home();
    final home = HomeCubit(repository, localChanges: changes.stream);
    addTearDown(home.close);
    addTearDown(changes.close);

    await open(tester, WalletOverviewPage(homeCubit: home));
    expect(find.text('—'), findsOneWidget);

    await home.load();
    await tester.pumpAndSettle();
    expect(find.text('—'), findsNothing);
    expect(find.textContaining('500.000'), findsNWidgets(2), reason: 'dòng tổng và dòng ví');

    repository.balance = 200000;
    changes.add(null);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.textContaining('200.000'), findsOneWidget);
  });

  testWidgets('chi tiết ví người khác chỉ có nút rời, không sửa hay xoá được', (tester) async {
    await open(tester, const WalletDetailPage(walletId: 'w2'));

    expect(find.text('Chỉ xem'), findsOneWidget);
    expect(find.text('Sửa'), findsNothing);
    expect(find.text('Xoá ví'), findsNothing);
    expect(find.byType(Switch), findsNothing);

    await tester.tap(find.text('Rời ví này'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Rời ví này').last);
    await tester.pumpAndSettle();
    expect(shares.calls, ['leave w2']);
  });

  group('ghi giao dịch', () {
    testWidgets('chỉ chọn được ví có quyền ghi, danh mục đổi theo chủ ví', (tester) async {
      await open(tester, const Scaffold(body: AddTransactionSheet()));
      await tester.tap(find.text('Chọn danh mục'));
      await tester.pumpAndSettle();
      expect(find.text('Riêng của Lan'), findsNothing);

      await tester.tap(find.text('Riêng của mình'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tiền mặt'));
      await tester.tap(find.text('Tiền mặt'));
      await tester.pumpAndSettle();
      expect(find.text('Quỹ xem'), findsNothing);

      await tester.tap(find.text('Quỹ chung'));
      await tester.pumpAndSettle();
      expect(find.text('Riêng của mình'), findsNothing, reason: 'chủ ví không có danh mục này');

      await tester.tap(find.text('Chọn danh mục'));
      await tester.pumpAndSettle();
      expect(find.text('Riêng của mình'), findsNothing);
      expect(find.text('Riêng của Lan'), findsOneWidget);
    });

    testWidgets('giao dịch người khác ghi: hiện tên, không sửa xoá được', (tester) async {
      await open(
        tester,
        TransactionDetailPage(
          transaction: Transaction(
            id: 't1',
            walletId: 'w2',
            description: 'Đi chợ',
            amount: 100000,
            type: TransactionType.expense,
            transactionDate: DateTime(2026, 1, 1),
            createdAt: DateTime(2026, 1, 1),
            createdByName: 'Lan',
            canEdit: false,
          ),
        ),
      );

      expect(find.text('Người ghi'), findsOneWidget);
      expect(find.text('Lan'), findsOneWidget);
      expect(find.text('Sửa'), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });
  });
}
