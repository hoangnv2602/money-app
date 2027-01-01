import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/category/domain/services/category_sort.dart';
import 'package:money_app/core/plan/plan_limits.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/sync_engine.dart';
import 'package:money_app/core/sync/sync_api.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/services/transaction_csv_exporter.dart';
import 'package:money_app/features/transaction_import/data/transaction_import_repository_impl.dart';
import 'package:money_app/features/transaction_import/domain/import_issue.dart';
import 'package:money_app/features/transaction_import/domain/import_plan.dart';
import 'package:money_app/features/transaction_import/domain/import_row.dart';
import 'package:money_app/features/transaction_import/domain/import_row_parser.dart';
import 'package:money_app/features/transaction_import/domain/import_table.dart';
import 'package:money_app/features/transaction_import/domain/table_reader.dart';
import 'package:money_app/features/transaction_import/domain/transaction_import_repository.dart';
import 'package:money_app/features/transaction_import/presentation/transaction_import_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_plan_limits.dart';

final _now = DateTime(2026, 12, 31, 9);

const _cash = Wallet(id: 'w1', customerId: 'c', name: 'Tiền mặt', balance: 500000, isDefault: true);
const _usd = Wallet(id: 'w2', customerId: 'c', name: 'Ví USD', balance: 0, currency: 'USD');

Category _category(String name, int type) =>
    Category(id: name, name: name, icon: 'x', color: '#000000', type: type);
final _categories = [
  _category('Ăn uống', 2),
  _category('Lương', 1),
  _category('Thu nhập khác', 1),
  _category('Đi vay', 3),
  _category('Thu nợ', 3),
  _category('Cho vay', 6),
];

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

(List<ImportRow>, List<ImportIssue>) _parse(String csv) =>
    ImportRowParser.parse(ImportTable.detect(TableReader.read(_bytes(csv))), now: _now);

ImportPlan _plan(String csv, {List<Transaction> history = const []}) {
  final (rows, issues) = _parse(csv);
  return ImportPlan.build(
    rows: rows,
    issues: issues,
    wallets: const [_cash, _usd],
    categories: _categories,
    history: history,
    defaultWallet: _cash,
  );
}

Transaction _transaction(
  TransactionType type,
  double amount, {
  String wallet = 'w1',
  String? category,
  String? note,
  String? person,
  int day = 1,
}) =>
    Transaction(
      id: '$type$amount$day',
      walletId: wallet,
      categoryId: category,
      description: '',
      amount: amount,
      type: type,
      transactionDate: DateTime(2026, 5, day, 20),
      note: note,
      counterparty: person,
      createdAt: _now,
    );

class _Wallets implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async =>
      const [_cash, _usd];
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Categories implements CategoryRepository {
  final created = <CreateCategoryRequest>[];

  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async => _categories;
  @override
  Future<List<CategoryGroup>> getCategoryGroups() async => const [
        CategoryGroup(id: 'thu', name: 'Thu nhập', types: {1}),
        CategoryGroup(id: 'chi', name: 'Chi tiêu', types: {2}),
      ];
  @override
  Future<Category> createCategory(CreateCategoryRequest request) async {
    created.add(request);
    return _category(request.name, request.transactionType);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Transactions implements TransactionRepository {
  List<Transaction> history = const [];

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async =>
      history;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Imports implements TransactionImportRepository {
  List<CreateTransactionRequest> requests = const [];
  List<String> undone = const [];

  @override
  Future<List<String>> importAll(List<CreateTransactionRequest> requests) async {
    this.requests = requests;
    return [for (var i = 0; i < requests.length; i++) '$i'];
  }

  @override
  Future<void> undo(List<String> ids) async => undone = ids;
}

class _Api implements SyncApi {
  @override
  Future<void> uploadPhoto(String transactionId, String photoId, Uint8List bytes) =>
      throw UnimplementedError();
  @override
  Future<Uint8List> downloadPhoto(String transactionId, String photoId) =>
      throw UnimplementedError();

  final calls = <String>[];
  bool offline = false;

  @override
  Future<void> push(String method, String path, Map<String, dynamic>? payload) async {
    if (offline) throw const AppException('Mất mạng', isOffline: true);
    calls.add(method);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late FakePlanLimits limits;
  test('đọc đúng các cách viết số tiền', () {
    final cases = <Object, double?>{
      '35.000': 35000,
      '35,000': 35000,
      '1.250.000 đ': 1250000,
      '-1,250,000': -1250000,
      '(50.000)': -50000,
      '1.234,56': 1234.56,
      r'$1,234.56': 1234.56,
      '12,5': 12.5,
      '12.50': 12.5,
      '0.125': 0.13,
      '+150000': 150000,
      '1.234': 1234,
      1.234: 1.234,
      'abc': null,
      '': null,
      '12a': null,
    };
    for (final MapEntry(key: text, value: expected) in cases.entries) {
      expect(ImportRowParser.parseAmount(text), expected, reason: '$text');
    }
  });

  test('đọc ngày, nhìn cả cột để biết tháng hay ngày đứng trước', () {
    List<DateTime> dates(List<String> cells) =>
        [for (final r in _parse('Ngày;Số tiền\n${cells.map((c) => '$c;1000').join('\n')}').$1) r.date];

    expect(dates(['03/04/2026']), [DateTime(2026, 4, 3, 12)]);
    expect(dates(['03/04/2026', '12/25/2026']), [DateTime(2026, 3, 4, 12), DateTime(2026, 12, 25, 12)]);
    expect(dates(['2026-04-03 18:05:00', '3-4-26', 'Thứ Sáu, 03/04/2026 6:05 PM']), [
      DateTime(2026, 4, 3, 18, 5),
      DateTime(2026, 4, 3, 12),
      DateTime(2026, 4, 3, 18, 5),
    ]);
    // Nhập buổi sáng: khoản của hôm nay không được thành giao dịch tương lai.
    expect(dates(['31/12/2026']), [_now]);
    expect(_parse('Ngày;Số tiền\n31/02/2026;1000').$2.single.reason, contains('ngày'));
  });

  test('CSV: dấu ngăn cột, ô có xuống dòng, BOM, UTF-16, sai bảng mã', () {
    final rows = _parse('\uFEFFDate,Amount,Note\r\n2026-01-02,"-1,500","Ăn ""ngon""\nvới bạn"\r\n').$1;
    expect(rows.single.amount, 1500);
    expect(rows.single.note, 'Ăn "ngon"\nvới bạn');

    expect(_parse('Ngày;Số tiền\n01/02/2026;12,5\n02/02/2026;7,25').$1.map((r) => r.amount), [12.5, 7.25]);

    final utf16 = [0xFF, 0xFE, for (final u in 'Ngày\tChi\n1/2/2026\t5'.codeUnits) ...[u & 255, u >> 8]];
    expect(TableReader.read(Uint8List.fromList(utf16)).first, ['Ngày', 'Chi']);

    for (final bad in [
      [0x4E, 0x67, 0xE0, 0x79, 0x2C],
      [0xD0, 0xCF, 0x11, 0xE0],
      [0x50, 0x4B, 1, 2],
      <int>[],
    ]) {
      expect(() => TableReader.read(Uint8List.fromList(bad)), throwsFormatException);
    }
  });

  test('chiều tiền: theo nhãn, theo dấu, không có gì thì theo danh mục', () {
    List<TransactionType> types(String csv) => [for (final t in _plan(csv).transactions) t.type];

    expect(types('Ngày;Loại;Số tiền\n1/2/2026;Thu nhập;5\n1/2/2026;Chi tiêu;5'),
        [TransactionType.income, TransactionType.expense]);
    expect(types('Ngày;Số tiền\n1/2/2026;5\n1/2/2026;-5'),
        [TransactionType.income, TransactionType.expense]);
    expect(types('Ngày;Số tiền;Danh mục\n1/2/2026;5;Lương\n1/2/2026;5;an uong\n1/2/2026;5;Lạ'),
        [TransactionType.income, TransactionType.expense, TransactionType.expense]);
  });

  test('file Money Lover: nhận cột loại tiền, chuyển giữa hai ví không thành thu chi', () {
    const header = 'Id\tNgày\tNhóm\tSố tiền\tĐơn vị tiền tệ\tGhi chú\tVí\n';
    final plan = _plan('${header}1\t01/02/2026\tChi sang sổ...\t-5000.00\tVND\t\tTiền mặt\n'
        '2\t01/02/2026\tThu từ sổ...\t5000.00\tVND\t\tTiền mặt\n'
        '3\t02/02/2026\tĂn uống\t-7.50\tUSD\tphở\tVí USD\n'
        '4\t02/02/2026\tĂn uống\t-9.00\tUSD\t\tTiền mặt');

    expect([for (final t in plan.transactions) t.type], [
      TransactionType.adjustmentDecrease,
      TransactionType.adjustmentIncrease,
      TransactionType.expense,
    ]);
    expect(plan.categoryGroups, isEmpty);
    expect(plan.issues.single.line, 5);
  });

  test('ví và loại tiền: không trộn USD vào ví VND', () {
    final plan = _plan('Ngày;Số tiền;Ví;Đơn vị tiền\n'
        '1/2/2026;5000;tien mat;đ\n1/2/2026;5;Ví USD;USD\n1/2/2026;7;Ví lạ;USD\n1/2/2026;8000;Ví khác;VND');

    expect([for (final t in plan.transactions) t.walletId], ['w1', 'w2', 'w1']);
    expect(plan.issues.single.line, 4);
    expect(plan.issues.single.reason, contains('USD'));
    expect(plan.balanceChanges, {'w1': -1300000, 'w2': -500});
  });

  test('khoản ngày tương lai trong file chưa làm đổi số dư hôm nay', () {
    final plan = _plan('Ngày;Số tiền;Ví\n1/2/2026;-5000;tien mat\n1/2/2099;-8000;tien mat');

    expect(plan.transactions, hasLength(2));
    expect(plan.balanceChanges, {'w1': -500000});
  });

  test('file app tự xuất thì nhập lại không sinh thêm gì, thiếu thì bù đúng phần thiếu', () {
    final history = [
      _transaction(TransactionType.expense, 35000, category: 'Ăn uống', note: 'Cà phê, bánh'),
      _transaction(TransactionType.expense, 35000, category: 'Ăn uống', note: 'Cà phê, bánh'),
      _transaction(TransactionType.income, 12.5, wallet: 'w2', category: 'Lương', day: 2),
      _transaction(TransactionType.transferOut, 100000, day: 3),
      _transaction(TransactionType.debtOut, 70000, category: 'Cho vay', person: 'Lan', day: 4),
      _transaction(TransactionType.debt, 20000, category: 'Thu nợ', person: 'Lan', day: 5),
      _transaction(TransactionType.adjustmentDecrease, 9000, day: 6),
    ];
    final csv = TransactionCsvExporter.build(
      history,
      const {'w1': 'VND', 'w2': 'USD'},
      walletNameById: const {'w1': 'Tiền mặt', 'w2': 'Ví USD'},
      categoryNameById: {for (final c in _categories) c.id: c.name},
    );

    final again = _plan(csv, history: history);
    expect((again.transactions.length, again.duplicates, again.issues.length), (0, 7, 0));

    final missingOne = _plan(csv, history: history.skip(1).toList());
    expect(missingOne.transactions.single.row.note, 'Cà phê, bánh');

    final fresh = _plan(csv);
    expect(fresh.issues, isEmpty);
    expect(fresh.categoryGroups, isEmpty);
    expect(fresh.balanceChanges, {'w1': -(70000 + 100000 + 70000 - 20000 + 9000) * 100, 'w2': 1250});
    final byLine = {for (final t in fresh.transactions) t.row.date.day: t};
    expect(byLine[3]!.type, TransactionType.adjustmentDecrease, reason: 'chuyển ví không phải chi');
    expect((byLine[4]!.type, byLine[4]!.row.person), (TransactionType.debtOut, 'Lan'));
    expect((byLine[5]!.type, byLine[5]!.category!.name), (TransactionType.debt, 'Thu nợ'));
  });

  test('Excel: bỏ trang trống và dòng tiêu đề báo cáo, đọc ô ngày, bỏ dòng tổng', () {
    final bytes = File('test/fixtures/import_sample.xlsx').readAsBytesSync();
    final (rows, issues) = ImportRowParser.parse(ImportTable.detect(TableReader.read(bytes)), now: _now);

    expect([for (final r in rows) (r.date, r.amount, r.isOutgoing, r.category)], [
      (DateTime(2026, 3, 4, 12), 35000.0, true, 'Ăn uống'),
      (DateTime(2026, 3, 5, 18, 30), 15000000.0, false, 'Lương'),
      (DateTime(2026, 3, 6, 12), 1250000.0, true, 'Nuôi mèo'),
    ]);
    expect(issues.single.reason, contains('số tiền'));
    expect(issues.single.line, 7, reason: 'đúng số dòng nhìn thấy trong Excel');
  });

  test('không có dòng tiêu đề thì chọn cột bằng tay được', () {
    final table = ImportTable.detect(TableReader.read(_bytes('1/2/2026;x;-5000\n2/2/2026;y;-6000')));
    expect(table.isReady, isFalse);
    expect(table.rows.length, 2);
  });

  group('lưu tại máy', () {
    late AppDatabase db;
    late SyncDao dao;
    late _Api api;
    late TransactionImportRepositoryImpl repository;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      dao = SyncDao(db);
      api = _Api();
      repository = TransactionImportRepositoryImpl(
          database: db, localDataSource: TransactionLocalDataSourceImpl(db), outbox: dao);
    });
    tearDown(() => db.close());

    List<CreateTransactionRequest> requests(int count) => [
          for (var i = 0; i < count; i++)
            CreateTransactionRequest(
              walletId: 'w1',
              categoryId: 'c',
              description: '$i',
              amount: 1000,
              transactionType: 2,
              transactionDate: _now,
            ),
        ];

    test('gửi hết trong một lượt đồng bộ dù nhiều hơn một lô, hoàn tác thì xoá sạch', () async {
      final ids = await repository.importAll(requests(450));
      expect(await db.select(db.transactionsTable).get(), hasLength(450));

      final engine = SyncEngine(db, dao, api);
      expect(await engine.pushPending(), (450, 0));
      expect(await dao.getPendingCount(), 0);

      await repository.undo(ids);
      expect(await db.select(db.transactionsTable).get(), isEmpty);
      await engine.pushPending();
      expect(api.calls.where((m) => m == 'DELETE'), hasLength(450));
    });

    test('mất mạng thì dừng ngay, không thử cả nghìn dòng', () async {
      await repository.importAll(requests(450));
      api.offline = true;

      expect(await SyncEngine(db, dao, api).pushPending(), (0, 0));
      expect(await dao.getPendingCount(), 450);
    });
  });

  group('màn nhập', () {
    late _Imports imports;
    late _Categories categories;
    late _Transactions transactions;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      imports = _Imports();
      categories = _Categories();
      sl.registerSingleton<CategorySortStore>(CategorySortStore(prefs));
      sl.registerSingleton<DateFormatCubit>(DateFormatCubit(prefs));
      sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(prefs));
      sl.registerSingleton<WalletRepository>(_Wallets());
      sl.registerSingleton<CategoryRepository>(categories);
      limits = FakePlanLimits.premium();
      sl.registerSingleton<PlanLimitsStore>(limits);
      transactions = _Transactions();
      sl.registerSingleton<TransactionRepository>(transactions);
      sl.registerSingleton<TransactionImportRepository>(imports);
    });
    tearDown(() => sl.reset());

    Future<void> open(WidgetTester tester, String csv) async {
      tester.view
        ..physicalSize = const Size(420, 2600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: TransactionImportPage(pickFile: () async => (name: 'a.csv', bytes: _bytes(csv))),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn file'));
      await tester.pumpAndSettle();
    }

    const csv = 'Ngày;Số tiền;Danh mục\n01/02/2026;-50000;Nuôi mèo\n02/02/2026;-20000;nuôi mèo\n'
        '03/02/2026;100000;Lương\nhỏng;5;x';

    testWidgets('tạo danh mục còn thiếu một lần, bù số dư, rồi hoàn tác được', (tester) async {
      await open(tester, csv);
      expect(find.text('Tạo mới "Nuôi mèo"'), findsOneWidget);
      expect(find.text('1 dòng không nhập được'), findsOneWidget);

      await tester.tap(find.text('Nhập 3 giao dịch'));
      await tester.pumpAndSettle();

      expect(categories.created.map((c) => (c.name, c.categoryGroupId)), [('Nuôi mèo', 'chi')]);
      final fix = imports.requests.first;
      expect((fix.transactionType, fix.amount, fix.categoryId), (8, 30000.0, null));
      expect(fix.transactionDate.isBefore(imports.requests[1].transactionDate), isTrue);
      expect(imports.requests.skip(1).map((r) => r.categoryId), ['Nuôi mèo', 'Nuôi mèo', 'Lương']);
      expect(find.text('Đã nhập 3 giao dịch'), findsOneWidget);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      expect(imports.undone, hasLength(4));
    });

    testWidgets('gói miễn phí thiếu danh mục chi thì báo, không nhập dở dang', (tester) async {
      limits.current = PlanLimits.free;
      await open(tester, csv);
      await tester.tap(find.text('Nhập 3 giao dịch'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Hãy chọn danh mục có sẵn cho: Nuôi mèo'), findsOneWidget);
      expect(categories.created, isEmpty);
      expect(imports.requests, isEmpty);
    });

    testWidgets('tắt giữ số dư thì không thêm khoản bù', (tester) async {
      await open(tester, csv);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.textContaining('530.000'), findsOneWidget);

      await tester.tap(find.text('Nhập 3 giao dịch'));
      await tester.pumpAndSettle();
      expect(imports.requests, hasLength(3));
    });

    testWidgets('tên gần giống người đã có thì hỏi, bật mới đổi', (tester) async {
      transactions.history = [
        _transaction(TransactionType.debtOut, 1, person: 'Hùng'),
        // Ví người khác chia sẻ không nằm trong sổ nợ của mình.
        _transaction(TransactionType.debtOut, 2, person: 'Mình', wallet: 'chung'),
      ];
      await open(
          tester,
          'Ngày;Số tiền;Danh mục;Người vay/cho vay\n01/02/2026;-50000;Cho vay;Hung\n'
          '02/02/2026;-20000;Cho vay;Lan\n03/02/2026;10000;Thu nợ;Lân\n04/02/2026;-5000;Cho vay;Minh\n'
          '05/02/2026;-7000;Ăn uống;Lân');
      expect(find.textContaining(RegExp('^Ghi .+ thành ')), findsNWidgets(2));
      expect(find.text('Ghi Lân thành Lan'), findsOneWidget);

      await tester.tap(find.text('Ghi Hung thành Hùng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nhập 5 giao dịch'));
      await tester.pumpAndSettle();
      expect(imports.requests.skip(1).map((r) => r.counterparty), ['Hùng', 'Lan', 'Lân', 'Minh', null]);
    });

    testWidgets('file không đọc được thì báo lỗi, vẫn chọn lại được', (tester) async {
      await open(tester, '');
      expect(find.text('File trống.'), findsOneWidget);
      expect(find.text('Chọn file'), findsOneWidget);
    });
  });
}
