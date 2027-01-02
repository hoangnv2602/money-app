import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/features/bank_inbox/domain/entities/bank_item.dart';
import 'package:money_app/features/bank_inbox/domain/entities/bank_notification.dart';
import 'package:money_app/features/bank_inbox/domain/repositories/bank_inbox_repository.dart';
import 'package:money_app/features/bank_inbox/domain/services/bank_inbox.dart';
import 'package:money_app/features/bank_inbox/domain/services/bank_notification_parser.dart';
import 'package:money_app/features/bank_inbox/presentation/cubit/bank_inbox_cubit.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';

final _at = DateTime(2026, 12, 31, 8, 15);

BankItem? _parse(String text, {String app = 'com.VCB', String title = ''}) =>
    BankNotificationParser.parse(BankNotification(
      id: 'n',
      packageName: app,
      title: title,
      text: text,
      postedAt: _at,
    ));

BankItem _item(
  String id, {
  BankItemSource source = BankItemSource.link,
  double amount = 45000,
  bool isIncome = false,
  DateTime? at,
  String bank = 'Vietcombank',
  String? walletId,
}) =>
    BankItem(
      id: id,
      source: source,
      bankName: bank,
      isIncome: isIncome,
      amount: amount,
      occurredAt: at ?? _at,
      walletId: walletId,
      notificationIds: source == BankItemSource.notification ? [id] : const [],
    );

Wallet _wallet(String id, String name, {String currency = 'VND', bool isDefault = false}) =>
    Wallet.fromJson({
      'id': id,
      'customerId': 'me',
      'name': name,
      'currency': currency,
      'walletType': 2,
      'initialBalance': 0,
      'balance': 0,
      'isDefault': isDefault,
      'createdAt': '2026-01-01T00:00:00Z',
    });

Transaction _transaction(double amount, TransactionType type, DateTime date) => Transaction(
      id: 't',
      walletId: 'w',
      description: '',
      amount: amount,
      type: type,
      transactionDate: date,
      createdAt: date,
    );

class _Repository implements BankInboxRepository {
  List<BankItem> linked = [];
  List<BankItem> notified = [];
  bool online = true;
  int serverCalls = 0;
  Completer<void>? slow;
  final changes = StreamController<void>.broadcast();

  @override
  Stream<void> get notificationChanges => changes.stream;
  @override
  bool get canReadNotifications => true;
  @override
  Future<bool> isReadingNotifications() async => true;
  @override
  Future<List<BankItem>> getLinkedItems() async {
    serverCalls++;
    final answer = [...linked];
    await slow?.future;
    return online ? answer : throw const AppException('Mất mạng', isOffline: true);
  }

  @override
  Future<List<BankItem>> getNotifiedItems() async => [...notified];
  @override
  Future<void> markHandled(BankItem item) async {
    if (item.source == BankItemSource.link) {
      if (!online) throw const AppException('Mất mạng', isOffline: true);
      linked.removeWhere((i) => i.id == item.id);
    }
    notified.removeWhere((i) => item.notificationIds.contains(i.id));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Ledger implements TransactionRepository {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async =>
      [_transaction(45000, TransactionType.expense, DateTime(2026, 12, 31, 20))];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('đọc thông báo', () {
    final cases = <(String, String, bool, double)>[
      (
        'com.VCB',
        'Số dư TK VCB 0011001234567 +2,000,000 VND lúc 31-12-2026 08:15:32. Số dư 5,000,000 VND. Ref MBVCB.123.LUONG',
        true,
        2000000
      ),
      (
        'com.mbmobile',
        'TK 03xxx567|GD: -85,000VND 31/12/26 08:15|SD: 1,234,567VND|ND: HIGHLANDS COFFEE',
        false,
        85000
      ),
      (
        'vn.com.techcombank.bb.app',
        'TK 1903xxx: + VND 1,500,000. So du: VND 9,000,000. ND: NGUYEN A CHUYEN TIEN',
        true,
        1500000
      ),
      (
        'mobile.acb.com.vn',
        'ACB: TK 1234567(VND) - 50,000 luc 08:15 31/12/2026. So du 1,000,000. GD: GRAB',
        false,
        50000
      ),
      (
        'com.vnpay.bidv',
        'TK1234 tại BIDV +500.000VND vào 08:15 31/12/2026. Số dư: 2.500.000VND. ND: hoan tien',
        true,
        500000
      ),
      ('com.vietinbank.ipay', 'Giao dịch: -1,200,000.00 VND. Số dư: 300,000.00 VND', false, 1200000),
      ('com.mservice.momotransfer', 'Bạn vừa nhận được 50.000đ từ NGUYEN VAN A', true, 50000),
      ('com.mservice.momotransfer', 'Thanh toán thành công 35.000đ cho Circle K', false, 35000),
      ('vn.com.vng.zalopay', 'Bạn đã chuyển 9.000đ tới B. Số dư 120.000đ', false, 9000),
    ];
    for (final (app, text, isIncome, amount) in cases) {
      test(text, () {
        final item = _parse(text, app: app)!;
        expect((item.isIncome, item.amount), (isIncome, amount));
      });
    }

    test('lấy phần nội dung làm ghi chú', () {
      expect(_parse('GD: -85,000VND|SD: 1,234,567VND|ND: HIGHLANDS  COFFEE')!.content,
          'HIGHLANDS COFFEE');
    });

    for (final text in [
      'Mã OTP của bạn là 123456 cho giao dịch -500,000 VND',
      'Giao dịch -500,000 VND không thành công',
      'Nhận ngay voucher 50.000đ khi thanh toán',
      'Hoá đơn điện 350.000đ sắp đến hạn thanh toán',
      'A yêu cầu chuyển tiền 200.000đ',
      'Số dư hiện tại 5,000,000 VND',
      'Thẻ của bạn -12.50 USD tại AMAZON',
      'Thẻ của bạn -1,200.00 USD tại AMAZON',
      'Bảo trì từ 01-12-2026 tới 02-12-2026',
      'Lãi suất mới 5,5%/năm cho khoản gửi 100.000.000đ',
    ]) {
      test('bỏ qua: $text', () => expect(_parse(text), isNull));
    }

    test('app không nằm trong danh sách thì không đọc', () {
      expect(_parse('-85,000VND', app: 'com.facebook.katana'), isNull);
    });
  });

  test('một khoản tới hai đường chỉ hiện một lần, xử lý xong thì mất cả hai', () async {
    final repository = _Repository()
      ..linked = [_item('server')]
      ..notified = [
        _item('may', source: BankItemSource.notification, at: _at.add(const Duration(minutes: 1))),
        _item('khac', source: BankItemSource.notification, amount: 9000),
      ];
    final cubit = BankInboxCubit(repository, _Ledger());

    await cubit.load();
    expect(cubit.state.items.map((i) => i.id), unorderedEquals(['server', 'khac']));
    expect(cubit.state.recordedIds, {'server'});

    await cubit.markHandled(cubit.state.items.firstWhere((i) => i.id == 'server'));
    expect(cubit.state.items.map((i) => i.id), ['khac']);
  });

  test('máy vừa đọc được thông báo mới thì khoản đó tự hiện, không gọi lại máy chủ', () async {
    final repository = _Repository()..linked = [_item('server')];
    final cubit = BankInboxCubit(repository, _Ledger());
    await cubit.load();

    // Hai tin tới sát nhau: lượt đọc chạy chồng mà vẫn phải đủ cả hai.
    for (final (id, amount) in [('m1', 9000.0), ('m2', 7000.0)]) {
      repository.notified.add(_item(id, source: BankItemSource.notification, amount: amount));
      repository.changes.add(null);
    }
    await pumpEventQueue();

    expect(cubit.state.items.map((i) => i.id), unorderedEquals(['server', 'm1', 'm2']));
    expect(repository.serverCalls, 1);
    await cubit.close();
  });

  test('câu trả lời cũ về trễ không làm khoản vừa xử lý hiện lại', () async {
    final repository = _Repository()..linked = [_item('server')];
    final cubit = BankInboxCubit(repository, _Ledger());
    await cubit.load();

    final slow = repository.slow = Completer<void>();
    final late = cubit.load();
    repository.slow = null;
    await cubit.markHandled(cubit.state.items.single);
    slow.complete();
    await late;

    expect(cubit.state.items, isEmpty);
  });

  test('hai khoản giống nhau thật thì không gộp mất một', () {
    final merged = BankInbox.merge(
      [_item('s1'), _item('s2')],
      [
        _item('m1', source: BankItemSource.notification),
        _item('m2', source: BankItemSource.notification),
        _item('m3', source: BankItemSource.notification),
      ],
    );
    expect(merged, hasLength(3));
  });

  test('mất mạng thì giữ danh sách cũ và báo lỗi khi xử lý', () async {
    final repository = _Repository()..linked = [_item('server')];
    final cubit = BankInboxCubit(repository, _Ledger());
    await cubit.load();

    repository.online = false;
    await cubit.load();
    expect(cubit.state.items, hasLength(1));
    expect(cubit.state.error, isNotNull);
    await expectLater(cubit.markHandled(cubit.state.items.single), throwsA(isA<AppException>()));
    expect(cubit.state.items, hasLength(1));
  });

  test('chọn ví: đã liên kết, rồi trùng tên, rồi mặc định; không bao giờ lấy ví ngoại tệ', () {
    final wallets = [
      _wallet('usd', 'Vietcombank USD', currency: 'USD', isDefault: true),
      _wallet('cash', 'Tiền mặt', isDefault: true),
      _wallet('vcb', 'vietcombank lương'),
      _wallet('mb', 'MB'),
    ];
    expect(BankInbox.walletFor(_item('a', walletId: 'mb'), wallets)!.id, 'mb');
    expect(BankInbox.walletFor(_item('a'), wallets)!.id, 'vcb');
    expect(BankInbox.walletFor(_item('a', bank: 'BIDV'), wallets)!.id, 'cash');
    expect(BankInbox.walletFor(_item('a'), [wallets.first]), isNull);
  });

  test('khoản thu không bị coi là đã ghi bởi khoản chi cùng số tiền', () {
    final spent = [_transaction(45000, TransactionType.expense, _at)];
    expect(BankInbox.looksRecorded(_item('a'), spent), isTrue);
    expect(BankInbox.looksRecorded(_item('a', isIncome: true), spent), isFalse);
  });
}
