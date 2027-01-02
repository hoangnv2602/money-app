import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/finance/finance_calculator.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/offline_writer.dart';
import 'package:money_app/core/sync/record_cache.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/event/data/datasources/event_remote_datasource.dart';
import 'package:money_app/features/event/data/repositories/event_repository_impl.dart';
import 'package:money_app/features/event/domain/entities/event.dart';
import 'package:money_app/features/event/domain/requests/create_event_request.dart';
import 'package:money_app/features/event/domain/requests/update_event_request.dart';
import 'package:money_app/features/event/presentation/cubit/travel_mode_cubit.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/services/category_suggester.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements SyncApi, EventRemoteDataSource {
  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) =>
      throw UnimplementedError();

  bool online = true;
  final pushed = <(String, String, Map<String, dynamic>?)>[];
  final events = <String, Event>{};

  void _guard() {
    if (!online) throw const AppException('Mất mạng', isOffline: true);
  }

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    _guard();
    pushed.add((method, path, payload));
    if (method == 'POST' && path == '/events') {
      final event = Event.fromJson(payload!);
      events[event.id] = event;
    }
  }

  @override
  Future<SyncChanges> getChanges(DateTime? since) async =>
      SyncChanges(serverTime: DateTime.utc(2026, 12, 31));

  @override
  Future<List<Event>> getEvents() async {
    _guard();
    return events.values.toList();
  }

  @override
  Future<Event> createEvent(CreateEventRequest request) async {
    _guard();
    final event = Event.fromJson(request.toJson());
    return events[event.id] = event;
  }

  @override
  Future<Event> updateEvent(String id, UpdateEventRequest request) async {
    _guard();
    return events[id]!;
  }

  @override
  Future<void> deleteEvent(String id) async {
    _guard();
    events.remove(id);
  }
}

class _NoRemote implements TransactionRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late _Server server;
  late SyncEngine engine;
  late EventRepositoryImpl events;
  late TransactionRepositoryImpl transactions;
  late FinanceService finance;

  final today = DateTime.now();
  final yesterday = DateTime(today.year, today.month, today.day - 1);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    server = _Server();
    final dao = SyncDao(db);
    engine = SyncEngine(db, dao, server);
    events = EventRepositoryImpl(
      server,
      OfflineWriter(dao, engine.pushPending),
      RecordCache(db, dao),
      db,
    );
    finance = FinanceService(FinanceLocalDataSourceImpl(db), db);
    transactions = TransactionRepositoryImpl(
      remoteDataSource: _NoRemote(),
      localDataSource: TransactionLocalDataSourceImpl(db),
      financeService: finance,
      outbox: dao,
    );
    for (final (id, currency) in [('w', 'VND'), ('usd', 'USD')]) {
      await db.into(db.walletsTable).insert(
          WalletsTableCompanion.insert(walletId: id, name: id, currency: Value(currency)));
    }
  });

  tearDown(() => db.close());

  Future<void> spend(String walletId, double amount, String eventId) =>
      transactions.createTransaction(CreateTransactionRequest(
        walletId: walletId,
        categoryId: 'c',
        description: 'x',
        amount: amount,
        transactionType: 2,
        transactionDate: yesterday,
        eventId: eventId,
      ));

  test('tạo lúc mất mạng: gắn được giao dịch ngay, và sự kiện lên server trước', () async {
    server.online = false;
    final trip = await events.createEvent(CreateEventRequest(name: ' Đà Lạt ', startDate: yesterday));
    await spend('w', 200, trip.id);
    await spend('usd', 40, trip.id);

    expect((await events.getEvents()).single.name, 'Đà Lạt');
    final totals = (await finance.eventTotals([trip.id]))[trip.id]!;
    expect(totals['VND']!.expense, 200);
    expect(totals['USD']!.expense, 40);

    server.online = true;
    await engine.pushPending();
    expect(server.pushed.map((p) => p.$2), ['/events', '/transactions', '/transactions']);
    expect(server.pushed.last.$3!['eventId'], trip.id);
  });

  test('xoá sự kiện thì giao dịch còn nguyên, chỉ thôi gắn', () async {
    final trip = await events.createEvent(CreateEventRequest(name: 'Huế', startDate: yesterday));
    await spend('w', 200, trip.id);

    await events.deleteEvent(trip.id);

    expect(await events.getLocalEvents(), isEmpty);
    final transaction = (await transactions.getTransactions()).single;
    expect(transaction.amount, 200);
    expect(transaction.eventId, isNull);
  });

  test('sửa mà bỏ ngày kết thúc và ví thì gửi giá trị "bỏ", không phải bỏ sót trường', () {
    final json = UpdateEventRequest(name: 'x', startDate: yesterday).toJson();

    expect(DateTime.parse(json['endDate'] as String).year, 1);
    expect(json['walletId'], '00000000-0000-0000-0000-000000000000');
  });

  test('chế độ du lịch tự tắt khi sự kiện đã kết thúc hoặc không còn', () async {
    SharedPreferences.setMockInitialValues({});
    final travel = TravelModeCubit(await SharedPreferences.getInstance(), events);
    final running = await events.createEvent(
        CreateEventRequest(name: 'Đang đi', startDate: yesterday, endDate: today));
    final ended = await events.createEvent(
        CreateEventRequest(name: 'Đã về', startDate: yesterday, endDate: yesterday));

    await travel.start(running.id);
    expect((await travel.activeEvent())?.id, running.id, reason: 'ngày cuối vẫn còn trong chuyến');

    await travel.start(ended.id);
    expect(await travel.activeEvent(), isNull);
    expect(travel.state, isNull);

    await travel.start('đã-xoá-ở-máy-khác');
    expect(await travel.activeEvent(), isNull);
    await travel.close();
  });

  test('khoản không tính vào báo cáo: ngoài thu chi và ngân sách, vẫn thuộc sự kiện', () {
    TxnRow row(int amount, {bool excluded = false}) => TxnRow(
          walletId: 'w',
          categoryId: 'c',
          amount: amount,
          type: TxnType.expense,
          date: DateTime(2026, 12, 5),
          currency: 'VND',
          excludeFromReport: excluded,
          eventId: 'e',
        );
    final rows = [row(300), row(1000, excluded: true)];
    final now = DateTime(2026, 12, 31);

    expect(
      FinanceCalculator.spent(
        rows: rows,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
        currency: 'VND',
        now: now,
      ),
      300,
    );
    expect(
      FinanceCalculator.categoryBreakdown(rows: rows, currency: 'VND', isIncomeSide: false)
          .single
          .amount,
      300,
    );
    expect(
      FinanceCalculator.eventTotals(rows: rows, eventId: 'e', now: now)['VND']!.expense,
      1300,
    );
  });

  test('sự kiện của ví người khác chia sẻ chỉ tính khoản trong đúng ví đó', () {
    TxnRow row(String walletId, int amount, {bool isShared = false}) => TxnRow(
          walletId: walletId,
          categoryId: 'c',
          amount: amount,
          type: TxnType.expense,
          date: DateTime(2026, 12, 5),
          currency: 'VND',
          eventId: 'e',
          isShared: isShared,
        );
    final rows = [row('mine', 1), row('ours', 20, isShared: true), row('other', 300, isShared: true)];
    int? spent(String? shared) => FinanceCalculator.eventTotals(
          rows: rows,
          eventId: 'e',
          sharedWalletId: shared,
          now: DateTime(2026, 12, 31),
        )['VND']?.expense;

    expect(spent('ours'), 20);
    expect(spent(null), 1);
  });

  test('sự kiện dùng được với ví nào', () {
    Wallet wallet(String id, {int? permission}) =>
        Wallet(id: id, customerId: 'c', name: id, balance: 0, sharePermission: permission);
    final day = DateTime(2026, 12, 5);
    final everywhere = Event(id: 'a', name: 'a', startDate: day);
    final trip = Event.fromJson(
        Event(id: 'b', name: 'b', startDate: day, walletId: 'ours', ownerName: 'An').toJson());

    expect(trip.isShared, isTrue);
    expect(trip.accepts(wallet('ours', permission: 2)), isTrue);
    expect(trip.accepts(wallet('mine')), isFalse);
    expect(everywhere.accepts(wallet('mine')), isTrue);
    expect(everywhere.accepts(wallet('ours', permission: 2)), isFalse);
  });

  test('gợi ý danh mục khi cùng số tiền lặp lại từ ba lần trong đúng ví đó', () {
    Category category(String id) => Category.fromJson({
          'id': id,
          'name': id,
          'icon': 'x',
          'color': '#000000',
          'transactionType': 2,
          'isActive': true,
          'isSystem': false,
          'categoryGroupId': 'g',
          'categoryGroupName': 'g',
          'displayOrder': 1,
        });
    Transaction paid(String categoryId) => Transaction(
          id: '',
          walletId: 'w',
          categoryId: categoryId,
          description: '',
          amount: 15000,
          type: TransactionType.expense,
          transactionDate: yesterday,
          createdAt: yesterday,
        );
    String? suggest(int times, {String walletId = 'w'}) => CategorySuggester.suggest(
          note: '',
          amount: 15000,
          walletId: walletId,
          categories: [category('an'), category('gui-xe')],
          history: [paid('an'), for (var i = 0; i < times; i++) paid('gui-xe')],
        )?.id;

    expect(suggest(2), isNull);
    expect(suggest(3), 'gui-xe');
    expect(suggest(3, walletId: 'khác'), isNull);
  });
}
