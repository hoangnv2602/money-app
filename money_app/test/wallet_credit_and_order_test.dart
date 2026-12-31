import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'package:money_app/features/wallet/domain/services/wallet_order.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';

Wallet _wallet(String id, {int? order, bool isActive = true, int? permission}) => Wallet(
      id: id,
      customerId: 'c',
      name: id,
      balance: 10,
      sortOrder: order,
      isActive: isActive,
      sharePermission: permission,
    );

Wallet _card({double balance = -1500000, int? dueDay = 10, bool isActive = true}) => Wallet(
      id: 'the',
      customerId: 'c',
      name: 'Visa',
      balance: balance,
      walletType: 5,
      creditLimit: 20000000,
      paymentDueDay: dueDay,
      isActive: isActive,
    );

class _Wallets implements WalletRepository {
  List<Wallet> wallets;
  final Map<String, int?> sent = {};
  _Wallets(this.wallets);

  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async =>
      [...wallets]..sort((a, b) => (a.sortOrder ?? 99).compareTo(b.sortOrder ?? 99));

  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async {
    sent[id] = request.sortOrder;
    wallets = [for (final w in wallets) w.id == id ? request.applyTo(w) : w];
    return wallets.firstWhere((w) => w.id == id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('thẻ tín dụng', () {
    test('hạn trả gần nhất khớp CreditCycle bên API', () {
      Wallet due(int day) => _card(dueDay: day);
      expect(due(10).nextDueDate(DateTime(2026, 12, 10, 23)), DateTime(2026, 12, 10));
      expect(due(10).nextDueDate(DateTime(2026, 12, 11)), DateTime(2027, 1, 10));
      expect(due(31).nextDueDate(DateTime(2027, 2, 1)), DateTime(2027, 2, 28));
      expect(due(30).nextDueDate(DateTime(2027, 1, 31)), DateTime(2027, 2, 28));
    });

    test('số nợ, số còn dùng được và lúc nào thì nhắc', () {
      expect(_card().owed, 1500000);
      expect(_card().availableCredit, 18500000);
      expect(_card(balance: 200000).owed, 0);

      expect(_card().creditDueInDays(DateTime(2026, 12, 4)), isNull);
      expect(_card().creditDueInDays(DateTime(2026, 12, 5)), 5);
      expect(_card().creditDueInDays(DateTime(2026, 12, 10, 22)), 0);
      expect(_card(balance: 0).creditDueInDays(DateTime(2026, 12, 8)), isNull);
      expect(_card(isActive: false).creditDueInDays(DateTime(2026, 12, 8)), isNull);
      expect(_card(dueDay: null).creditDueInDays(DateTime(2026, 12, 8)), isNull);
    });

    test('sửa lúc mất mạng: 0 là bỏ ngày, null là giữ', () {
      expect(const UpdateWalletRequest(paymentDueDay: 0).applyTo(_card()).paymentDueDay, isNull);
      expect(const UpdateWalletRequest(name: 'x').applyTo(_card()).paymentDueDay, 10);
    });
  });

  test('lưu trữ ví thì thôi làm ví mặc định', () {
    const wallet = Wallet(id: 'a', customerId: 'c', name: 'a', balance: 0, isDefault: true);
    expect(const UpdateWalletRequest(isActive: false).applyTo(wallet).isDefault, isFalse);
  });

  test('kéo trong một nhóm không làm ví nhóm khác đổi chỗ', () {
    final all = [for (final id in ['a', 'X', 'b', 'c']) _wallet(id)];
    final group = [all[0], all[2], all[3]];
    expect(WalletOrder.move(all, group, 0, 2).map((w) => w.id), ['b', 'X', 'c', 'a']);
    expect(WalletOrder.move(all, group, 2, 0).map((w) => w.id), ['c', 'X', 'a', 'b']);
  });

  test('ví lưu trữ tách riêng, vẫn tra được; đổi thứ tự chỉ gửi ví đổi chỗ', () async {
    final repository = _Wallets([
      _wallet('a', order: 0),
      _wallet('b', order: 1),
      _wallet('c', order: 2),
      _wallet('cu', isActive: false),
      _wallet('chung', permission: 1),
    ]);
    final cubit = WalletCubit(repository);
    await cubit.loadWallets();

    WalletLoaded state() => cubit.state as WalletLoaded;
    expect(state().wallets.map((w) => w.id), ['a', 'b', 'c']);
    expect(state().archivedWallets.map((w) => w.id), ['cu']);
    expect(state().allWallets.map((w) => w.id), ['a', 'b', 'c', 'chung', 'cu']);
    expect(state().totalBalance, 30);

    final wallets = state().wallets;
    await cubit.reorderWallets([wallets[0], wallets[2], wallets[1]]);
    expect(repository.sent, {'c': 1, 'b': 2});
    expect(state().wallets.map((w) => w.id), ['a', 'c', 'b']);
    await cubit.close();
  });
}
