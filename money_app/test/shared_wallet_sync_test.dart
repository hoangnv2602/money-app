import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:money_app/features/transaction/presentation/widgets/transaction_day_card.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/category/data/datasources/category_local_datasource.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_local_datasource.dart';

/// Server có một ví của mình, và ví của Lan mà mình có thể được chia sẻ hay không.
class _Server implements SyncApi {
  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) =>
      throw UnimplementedError();

  List<SharedWallet>? shared = const [];
  bool forbidWrites = false;
  final List<DateTime?> asked = [];

  static final _createdAt = DateTime.utc(2026, 1, 1);

  @override
  Future<SyncChanges> getChanges(DateTime? since) async {
    asked.add(since);
    final everything = since == null;
    final sharing = shared?.isNotEmpty ?? false;

    SyncItem item(Map<String, dynamic> data) => SyncItem(
        id: data['id'] as String, isDeleted: false, updatedAt: _createdAt, data: data);

    Map<String, dynamic> wallet(String id, String owner) => {
          'id': id,
          'customerId': owner,
          'name': id,
          'currency': 'VND',
          'initialBalance': 1000000,
          'walletType': 1,
          'color': '#2563EB',
          'icon': 'safe',
          'updatedAt': _createdAt.toIso8601String(),
          'createdAt': _createdAt.toIso8601String(),
        };
    Map<String, dynamic> transaction(String id, String walletId, {String? by}) => {
          'id': id,
          'walletId': walletId,
          'categoryId': walletId == 'cua-lan' ? 'danh-muc-lan' : null,
          'description': id,
          'amount': 100000,
          'transactionType': 2,
          'transactionDate': DateTime.utc(2026, 1, 1).toIso8601String(),
          'createdAt': _createdAt.toIso8601String(),
          'createdByName': by,
        };

    return SyncChanges(
      serverTime: DateTime.utc(2026, 8, 16, 12),
      sharedWallets: shared,
      wallets: [
        if (everything) item(wallet('cua-minh', 'toi')),
        if (everything && sharing) item(wallet('cua-lan', 'lan')),
      ],
      categories: [
        if (everything && sharing)
          item({
            'id': 'danh-muc-lan',
            'name': 'Tiền chợ',
            'transactionType': 2,
            'isSystem': false,
            'ownerId': 'lan',
            'createdAt': _createdAt.toIso8601String(),
          }),
      ],
      transactions: [
        if (everything) item(transaction('minh-tieu', 'cua-minh')),
        if (everything && sharing) item(transaction('lan-tieu', 'cua-lan', by: 'Lan')),
      ],
    );
  }

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    if (forbidWrites) throw const AppException('Không có quyền', statusCode: 403);
  }
}

SharedWallet _lan({int permission = 2}) => SharedWallet(
    walletId: 'cua-lan', ownerId: 'lan', ownerName: 'Lan', permission: permission);

void main() {
  late AppDatabase db;
  late SyncDao dao;
  late _Server server;
  late SyncEngine engine;
  late FinanceService finance;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    server = _Server();
    engine = SyncEngine(db, dao, server);
    finance = FinanceService(FinanceLocalDataSourceImpl(db), db);
  });

  tearDown(() => db.close());

  TransactionLocalDataSource transactions() => TransactionLocalDataSourceImpl(db);

  Future<List<String>> walletIds() async =>
      [for (final w in await WalletLocalDataSourceImpl(db).getWallets()) w.id]..sort();

  Future<void> sync() async => expect((await engine.syncNow()).error, isNull);

  test('được chia sẻ thêm ví thì tải lại từ đầu để có giao dịch cũ của ví đó', () async {
    await sync();
    expect(await walletIds(), ['cua-minh']);
    expect((await WalletLocalDataSourceImpl(db).getWallets()).single.icon, 'safe');

    server.shared = [_lan()];
    server.asked.clear();
    await sync();

    expect(server.asked.first, isNotNull);
    expect(server.asked.last, isNull);
    expect(await walletIds(), ['cua-lan', 'cua-minh']);
    expect(await transactions().getTransactions(walletId: 'cua-lan'), hasLength(1));

    // Lượt sau không còn gì mới: chỉ hỏi tiếp từ mốc, không tải lại nữa.
    server.asked.clear();
    await sync();
    expect(server.asked, [isNotNull]);
  });

  test('tiền trong ví chia sẻ không lẫn vào tổng của mình, xem riêng thì vẫn đủ', () async {
    server.shared = [_lan()];
    await sync();

    final start = DateTime(2025), end = DateTime(2026, 12, 31);
    expect((await finance.totals(start: start, end: end)).expense, Money.toStorage(100000));
    expect(
        (await finance.totals(walletId: 'cua-lan', start: start, end: end)).expense,
        Money.toStorage(100000));
    expect([for (final t in await transactions().getTransactions()) t.id], ['minh-tieu']);
  });

  test('biết ai ghi, và chỉ sửa được giao dịch của mình trong ví được phép ghi', () async {
    server.shared = [_lan()];
    await sync();
    await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'minh-ghi-ho',
          walletId: 'cua-lan',
          description: 'x',
          amount: 1,
          transactionType: 2,
          transactionDate: DateTime(2026, 1, 1),
        ));

    Future<Map<String, bool>> editable() async => {
          for (final t in await transactions().getTransactions(walletId: 'cua-lan'))
            t.id: t.canEdit,
        };

    expect(await editable(), {'lan-tieu': false, 'minh-ghi-ho': true});
    final lan = (await transactions().getTransactions(walletId: 'cua-lan'))
        .firstWhere((t) => t.id == 'lan-tieu');
    expect(lan.createdByName, 'Lan');

    final l10n = lookupAppLocalizations(const Locale('vi'));
    final mine = (await transactions().getTransactions(walletId: 'cua-lan'))
        .firstWhere((t) => t.id == 'minh-ghi-ho');
    expect(recorderLabel(l10n, lan), 'Lan ghi');
    expect(recorderLabel(l10n, mine), 'Bạn ghi');
    final alone = (await transactions().getTransactions()).first;
    expect(recorderLabel(l10n, alone), isNull, reason: 'ví chỉ mình ghi thì không lặp ở từng dòng');

    // Lan hạ quyền xuống chỉ xem: ví không "thay đổi" nhưng quyền phải đổi theo.
    server.shared = [_lan(permission: 1)];
    await sync();
    expect(await editable(), {'lan-tieu': false, 'minh-ghi-ho': false});
  });

  test('danh mục xếp theo chữ cái tiếng Việt, "Ă" đứng cùng "A" chứ không sau "Z"', () async {
    final local = CategoryLocalDataSourceImpl(db);
    await local.saveCategories([
      for (final name in ['Sức khoẻ', 'Đầu tư', 'Con cái', 'Ăn uống'])
        Category(id: name, name: name, icon: 'star', color: '#000000'),
    ]);

    expect((await local.getCategories()).map((c) => c.name),
        ['Ăn uống', 'Con cái', 'Đầu tư', 'Sức khoẻ']);
  });

  test('danh mục riêng của chủ ví không lẫn vào danh mục của mình', () async {
    server.shared = [_lan()];
    await sync();

    final all = await CategoryLocalDataSourceImpl(db).getCategories();
    expect(all.map((c) => c.id), contains('danh-muc-lan'));
    expect(all.mine, isEmpty);
    expect(all.ofWalletOwner('lan').map((c) => c.id), ['danh-muc-lan']);
    expect(all.ofWalletOwner('nguoi-khac'), isEmpty);
  });

  test('bị gỡ khỏi ví thì ví, giao dịch, danh mục và thao tác chờ gửi đều biến mất', () async {
    server.shared = [_lan()];
    await sync();
    await dao.queueForSync(
      entityType: 'transaction',
      entityId: 'lan-tieu',
      actionType: SyncActionType.update,
      payload: const {'note': 'x'},
    );

    server
      ..shared = const []
      ..forbidWrites = false;
    await engine.pull();

    expect(await walletIds(), ['cua-minh']);
    expect(await transactions().getTransactions(walletId: 'cua-lan'), isEmpty);
    expect(await transactions().getTransactions(), hasLength(1));
    expect(await CategoryLocalDataSourceImpl(db).getCategories(), isEmpty);
    expect(await dao.getPendingCount(), 0);
  });

  test('server cũ chưa biết chia sẻ ví thì không xoá gì', () async {
    server.shared = [_lan()];
    await sync();
    server.shared = null;
    await sync();

    expect(await walletIds(), ['cua-lan', 'cua-minh']);
  });

  test('mất quyền ghi thì bỏ giao dịch chờ gửi, không để nó chặn cả hàng', () async {
    server.shared = [_lan()];
    await sync();
    await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 'chua-gui',
          walletId: 'cua-lan',
          description: 'x',
          amount: 1,
          transactionType: 2,
          transactionDate: DateTime(2026, 1, 1),
          isSynced: const Value(false),
        ));
    await dao.queueForSync(
      entityType: 'transaction',
      entityId: 'chua-gui',
      actionType: SyncActionType.create,
      payload: const {'id': 'chua-gui'},
    );

    server
      ..shared = [_lan(permission: 1)]
      ..forbidWrites = true;
    await sync();

    expect(await dao.getPendingCount(), 0);
    expect([
      for (final t in await transactions().getTransactions(walletId: 'cua-lan')) t.id
    ], ['lan-tieu']);
  });
}
