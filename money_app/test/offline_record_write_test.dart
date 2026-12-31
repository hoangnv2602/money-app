import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/offline_writer.dart';
import 'package:money_app/core/sync/record_cache.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/features/category/data/datasources/category_local_datasource.dart';
import 'package:money_app/features/category/data/datasources/category_remote_datasource.dart';
import 'package:money_app/features/category/data/repositories/category_repository_impl.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/category/domain/requests/update_category_request.dart';
import 'package:money_app/features/recurring_transaction/data/datasources/recurring_transaction_remote_datasource.dart';
import 'package:money_app/features/recurring_transaction/data/repositories/recurring_transaction_repository_impl.dart';
import 'package:money_app/features/recurring_transaction/domain/entities/recurring_transaction.dart';
import 'package:money_app/features/recurring_transaction/domain/requests/create_recurring_transaction_request.dart';
import 'package:money_app/features/recurring_transaction/domain/requests/update_recurring_transaction_request.dart';
import 'package:money_app/features/reminder/data/datasources/reminder_remote_datasource.dart';
import 'package:money_app/features/reminder/data/repositories/reminder_repository_impl.dart';
import 'package:money_app/features/reminder/data/services/reminder_notification_scheduler.dart';
import 'package:money_app/features/reminder/domain/entities/reminder.dart';
import 'package:money_app/features/reminder/domain/requests/create_reminder_request.dart';
import 'package:money_app/features/reminder/domain/requests/update_reminder_request.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_local_datasource.dart';

const _offline = AppException('Không kết nối được tới máy chủ.', isOffline: true);

/// Server giả, giữ dữ liệu theo đường dẫn. Cả gọi thẳng lẫn hàng đợi đều đi qua đây.
class _Server implements SyncApi {
  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) =>
      throw UnimplementedError();

  bool online = true;
  AppException? reject;
  final List<String> log = [];
  final Map<String, Map<String, dynamic>> rows = {};

  void _guard() {
    if (!online) throw _offline;
    if (reject case final error?) throw error;
  }

  Map<String, dynamic> call(String method, String path, [Map<String, dynamic>? body]) {
    _guard();
    log.add('$method ${path.split('/')[1]}');
    if (method == 'POST') {
      final id = body!['id'] as String;
      return rows.putIfAbsent('$path/$id', () => {...body});
    }
    final row = rows[path];
    if (row == null) throw const AppException('Không tìm thấy', statusCode: 404);
    if (method == 'DELETE') return rows.remove(path)!;
    return row..addAll(body!);
  }

  List<Map<String, dynamic>> list(String prefix) {
    if (!online) throw _offline;
    return [
      for (final e in rows.entries)
        if (e.key.startsWith('$prefix/')) e.value,
    ];
  }

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async =>
      call(method, path, payload);

  @override
  Future<SyncChanges> getChanges(DateTime? since) async =>
      SyncChanges(serverTime: DateTime.utc(2026, 8, 16, 12));
}

class _Reminders implements ReminderRemoteDataSource {
  final _Server s;
  _Reminders(this.s);
  @override
  Future<List<Reminder>> getReminders() async =>
      s.list('/reminders').map(Reminder.fromJson).toList();
  @override
  Future<Reminder> createReminder(CreateReminderRequest r) async =>
      Reminder.fromJson(s.call('POST', '/reminders', r.toJson()));
  @override
  Future<Reminder> updateReminder(String id, UpdateReminderRequest r) async =>
      Reminder.fromJson(s.call('PUT', '/reminders/$id', r.toJson()));
  @override
  Future<void> deleteReminder(String id) async => s.call('DELETE', '/reminders/$id');
}

class _Categories implements CategoryRemoteDataSource {
  final _Server s;
  _Categories(this.s);
  @override
  Future<List<Category>> getCategories() async => s
      .list('/categories')
      .map((j) => Category.fromJson({...j, 'isSystem': false, 'categoryGroupName': 'Thiết yếu'}))
      .toList();
  @override
  Future<List<CategoryGroup>> getCategoryGroups() async {
    s.list('/categories');
    return const [CategoryGroup(id: 'g-1', name: 'Thiết yếu', types: {2})];
  }

  @override
  Future<Category> createCategory(CreateCategoryRequest r) async =>
      Category.fromJson(s.call('POST', '/categories', r.toJson()));
  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest r) async =>
      Category.fromJson(s.call('PUT', '/categories/$id', r.toJson()));
  @override
  Future<void> deleteCategory(String id) async => s.call('DELETE', '/categories/$id');
  @override
  Future<void> mergeCategory(String id, String targetId) async {
    s._guard();
    s.log.add('MERGE $id $targetId');
  }
}

class _Recurring implements RecurringTransactionRemoteDataSource {
  final _Server s;
  _Recurring(this.s);
  static const _path = '/recurring-transactions';
  RecurringTransaction _parse(Map<String, dynamic> j) => RecurringTransaction.fromJson({
        'customerId': 'k',
        'nextRunDate': j['startDate'],
        'createdAt': '2026-08-01T00:00:00Z',
        ...j,
      });
  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() async =>
      s.list(_path).map(_parse).toList();
  @override
  Future<RecurringTransaction> getRecurringTransaction(String id) async =>
      _parse(s.rows['$_path/$id']!);
  @override
  Future<RecurringTransaction> createRecurringTransaction(
          CreateRecurringTransactionRequest r) async =>
      _parse(s.call('POST', _path, r.toJson()));
  @override
  Future<RecurringTransaction> updateRecurringTransaction(
          String id, UpdateRecurringTransactionRequest r) async =>
      _parse(s.call('PUT', '$_path/$id', r.toJson()));
  @override
  Future<void> deleteRecurringTransaction(String id) async => s.call('DELETE', '$_path/$id');
}

class _NoAlarms implements ReminderAlarms {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late SyncDao dao;
  late _Server server;
  late SyncEngine engine;
  late ReminderRepositoryImpl reminders;
  late CategoryRepositoryImpl categories;
  late RecurringTransactionRepositoryImpl recurring;
  late int synced;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    server = _Server();
    synced = 0;
    engine = SyncEngine(db, dao, server);
    final cache = RecordCache(db, dao);
    final writer = OfflineWriter(dao, engine.pushPending);
    final categoryLocal = CategoryLocalDataSourceImpl(db);

    reminders = ReminderRepositoryImpl(
      _Reminders(server),
      ReminderNotificationScheduler(_NoAlarms(), isEnabled: () => false),
      writer,
      cache,
    );
    categories = CategoryRepositoryImpl(
        _Categories(server), categoryLocal, writer, cache, () async => synced++);
    recurring = RecurringTransactionRepositoryImpl(
      _Recurring(server),
      WalletLocalDataSourceImpl(db),
      categoryLocal,
      writer,
      cache,
    );

    await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
          walletId: 'w-1',
          name: 'Ví USD',
          currency: const Value('USD'),
        ));
  });

  tearDown(() => db.close());

  CreateReminderRequest reminder(String title) =>
      CreateReminderRequest(title: title, remindAt: DateTime.now().add(const Duration(days: 1)));

  const coffee = CreateCategoryRequest(
    name: 'Cà phê',
    icon: 'coffee',
    color: '#000000',
    categoryGroupId: 'g-1',
    transactionType: 2,
  );

  test('gộp danh mục: còn giao dịch chưa gửi thì chặn, gửi được rồi mới gộp', () async {
    Future<void> queue(String id, String categoryId) => dao.queueForSync(
          entityType: 'transaction',
          entityId: id,
          actionType: SyncActionType.create,
          payload: {'id': id, 'categoryId': categoryId},
        );

    server.online = false;
    await queue('tx-1', 'nguon');
    await expectLater(categories.mergeCategory('nguon', 'dich'), throwsA(isA<AppException>()));

    server.online = true;
    await categories.mergeCategory('nguon', 'dich');
    expect(server.log, ['POST transactions', 'MERGE nguon dich']);
    expect(synced, 1);

    // Thao tác hỏng không liên quan thì không được chặn mãi.
    server.reject = const AppException('Dữ liệu không hợp lệ', statusCode: 400);
    await queue('tx-2', 'khac');
    await engine.pushPending();
    server.reject = null;
    await categories.mergeCategory('nguon', 'dich');
    expect(server.log.last, 'MERGE nguon dich');
  });

  test('hoá đơn: tạo và bỏ qua kỳ lúc mất mạng, trả xong không thành chờ gửi', () async {
    server.online = false;
    final due = DateTime(2026, 12, 5, 9);
    final bill = await recurring.createRecurringTransaction(CreateRecurringTransactionRequest(
      walletId: 'w-1',
      categoryId: 'c',
      description: 'Internet',
      amount: 10,
      transactionType: 2,
      dayOfMonth: 5,
      startDate: due,
      isBill: true,
    ));
    await recurring.updateRecurringTransaction(
        bill.id, UpdateRecurringTransactionRequest(skipDueDate: due));
    expect((await recurring.watchActiveBills().first).single.nextOccurrence.toLocal(),
        DateTime(2027, 1, 5, 9));

    // Còn chờ gửi thì lần trả sau không được làm mất dấu đó.
    await recurring.markBillPaid(bill.id, DateTime(2027, 1, 5, 9));
    final row = await db.select(db.cachedRecordsTable).getSingle();
    expect(row.isSynced, isFalse);
    expect((await recurring.getLocalRecurringTransactions()).single.nextOccurrence.toLocal(),
        DateTime(2027, 2, 5, 9));
  });

  test('đọc danh sách thì đợi cả thao tác đang gửi dở', () async {
    await dao.queueForSync(
      entityType: 'transaction',
      entityId: 'tx-1',
      actionType: SyncActionType.create,
      payload: {'id': 'tx-1'},
    );
    final sending = engine.pushPending();
    while (await dao.getPendingCount() > 0) {
      await Future<void>.delayed(Duration.zero);
    }

    server.log.clear();
    await recurring.getRecurringTransactions();
    expect(await dao.hasUnsent(), isFalse);
    await sending;
  });

  test('có mạng thì ghi thẳng, không để lại gì trong hàng đợi', () async {
    await reminders.createReminder(reminder('Tiền nhà'));

    expect(server.log, ['POST reminders']);
    expect(await dao.getPendingCount(), 0);
  });

  test('server từ chối thì báo ngay chứ không xếp hàng', () async {
    server.reject = const AppException('Danh mục đang được dùng', statusCode: 409);

    await expectLater(categories.deleteCategory('c'), throwsA(isA<AppException>()));
    expect(await dao.getPendingCount(), 0);
  });

  test('nhắc nhở: tạo, sửa hai lần, xoá lúc mất mạng rồi gửi lên đủ', () async {
    final kept = await reminders.createReminder(reminder('Có sẵn'));
    await reminders.getReminders();
    server.online = false;

    final created = await reminders.createReminder(reminder('Tạo offline'));
    await reminders.updateReminder(created.id, const UpdateReminderRequest(title: 'Tên mới'));
    await reminders.updateReminder(created.id, const UpdateReminderRequest(isSent: true));
    await reminders.deleteReminder(kept.id);

    final offline = await reminders.getReminders();
    expect(offline.map((r) => (r.title, r.isSent)), [('Tên mới', true)]);

    server.online = true;
    server.log.clear();
    final synced = await reminders.getReminders();

    expect(server.log, ['POST reminders', 'PUT reminders', 'DELETE reminders']);
    expect(server.rows.values.single, containsPair('title', 'Tên mới'),
        reason: 'lần sửa sau không được đè mất trường của lần sửa trước');
    expect(server.rows.values.single, containsPair('isSent', true));
    expect(synced.map((r) => r.id), [created.id]);
    expect(await dao.getPendingCount(), 0);
  });

  test('chưa từng tải được thì báo lỗi mạng, đã tải mà rỗng thì hiện rỗng', () async {
    server.online = false;
    await expectLater(reminders.getReminders(), throwsA(isA<AppException>()));

    server.online = true;
    await reminders.getReminders();
    server.online = false;
    expect(await reminders.getReminders(), isEmpty);
  });

  test('danh mục tạo offline dùng được ngay, và lên server trước quy tắc trỏ tới nó', () async {
    await categories.getCategoryGroups();
    server.online = false;

    expect((await categories.getCategoryGroups()).single.types, {2});
    final category = await categories.createCategory(coffee);
    final rule = await recurring.createRecurringTransaction(CreateRecurringTransactionRequest(
      categoryId: category.id,
      walletId: 'w-1',
      description: 'Cà phê tháng',
      amount: 5,
      transactionType: 2,
      startDate: DateTime.utc(2026, 9, 1),
    ));

    expect((await categories.getCategories()).single.groupName, 'Thiết yếu');
    expect((rule.walletCurrency, rule.categoryName), ('USD', 'Cà phê'));
    expect((await recurring.getRecurringTransactions()).single.id, rule.id);

    server.online = true;
    server.log.clear();
    await engine.pushPending();

    expect(server.log, ['POST categories', 'POST recurring-transactions']);
    expect((await db.select(db.categoriesTable).getSingle()).isSynced, isTrue);
  });

  test('tạo danh mục con rồi bỏ cha lúc mất mạng: hiện đúng ngay và lên server', () async {
    await categories.getCategoryGroups();
    final parent = await categories.createCategory(coffee);
    server.online = false;

    final child = await categories.createCategory(CreateCategoryRequest(
      name: 'Cà phê sữa',
      icon: 'coffee',
      color: '#000000',
      categoryGroupId: 'g-1',
      parentCategoryId: parent.id,
      transactionType: 2,
    ));
    Future<Category> local() async =>
        (await categories.getCategories()).firstWhere((c) => c.id == child.id);
    expect((await local()).parentCategoryName, parent.name);

    await categories.updateCategory(child.id, const UpdateCategoryRequest(name: 'Bạc xỉu'));
    expect((await local()).parentCategoryId, parent.id, reason: 'đổi tên không được làm mất cha');

    await categories.updateCategory(
      child.id,
      const UpdateCategoryRequest(parentCategoryId: UpdateCategoryRequest.noParent),
    );
    expect((await local()).parentCategoryId, isNull);

    server.online = true;
    await engine.pushPending();
    expect(server.rows['/categories/${child.id}']!['parentCategoryId'],
        UpdateCategoryRequest.noParent);
  });

  test('làm mới từ server không đè danh mục đang chờ gửi, kể cả danh mục vừa xoá', () async {
    final a = await categories.createCategory(coffee);
    server.online = false;
    await categories.deleteCategory(a.id);

    await CategoryLocalDataSourceImpl(db).saveCategories([a]);

    expect((await db.select(db.categoriesTable).getSingle()).isDeleted, isTrue);
  });

  test('không xoá offline được danh mục đang có giao dịch', () async {
    final a = await categories.createCategory(coffee);
    await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 't',
          walletId: 'w-1',
          categoryId: Value(a.id),
          description: 'x',
          amount: 100,
          transactionType: 2,
          transactionDate: DateTime.now(),
        ));
    server.online = false;

    await expectLater(categories.deleteCategory(a.id), throwsA(isA<AppException>()));
    expect(await dao.getPendingCount(), 0);
  });

  test('sửa offline mà server từ chối thì trả về bản của server, không kẹt hàng đợi', () async {
    final a = await reminders.createReminder(reminder('Gốc'));
    await reminders.getReminders();
    server.online = false;
    await reminders.updateReminder(a.id, const UpdateReminderRequest(title: 'Bị từ chối'));

    server
      ..online = true
      ..reject = const AppException('Không hợp lệ', statusCode: 400);
    await engine.pushPending();
    server.reject = null;

    expect((await reminders.getReminders()).single.title, 'Gốc');
    expect(await dao.getPendingCount(), 0);
  });

  test('máy khác đã xoá trước thì thao tác xoá coi như xong', () async {
    final a = await reminders.createReminder(reminder('A'));
    await reminders.getReminders();
    server.online = false;
    await reminders.deleteReminder(a.id);
    server
      ..online = true
      ..rows.clear();

    await engine.pushPending();

    expect(await dao.getPendingCount(), 0);
    expect(await db.select(db.cachedRecordsTable).get(), isEmpty);
  });

  test('app bị tắt lúc đang gửi thì lần sau vẫn gửi tiếp', () async {
    server.online = false;
    await reminders.createReminder(reminder('A'));
    final item = (await dao.getPendingItems()).single;
    await dao.markAsSyncing(item.id);

    server.online = true;
    await engine.pushPending();

    expect(server.log, ['POST reminders']);
  });

  test('gọi gửi dồn dập cùng lúc vẫn chỉ gửi một lần', () async {
    server.online = false;
    await reminders.createReminder(reminder('A'));
    server.online = true;

    await Future.wait([engine.pushPending(), engine.pushPending(), engine.pushPending()]);

    expect(server.log, ['POST reminders']);
  });

  test('đồng bộ lần thứ hai vẫn chạy và mốc đồng bộ được ghi lại', () async {
    expect((await engine.syncNow()).error, isNull);
    expect((await engine.syncNow()).error, isNull);
  });
}
