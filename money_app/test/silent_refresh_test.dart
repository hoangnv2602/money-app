import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/home/domain/entities/home_overview.dart';
import 'package:money_app/features/home/domain/repositories/home_repository.dart';
import 'package:money_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';

/// Nạp lại sau một thao tác nhỏ (đóng sheet thêm giao dịch) không được quét sạch màn
/// hình rồi vẽ lại: dữ liệu gần như y hệt, nhưng người dùng thấy cả trang chớp một nhịp.
class _FakeHomeRepository implements HomeRepository {
  bool fail = false;
  int calls = 0;

  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async {
    calls++;
    if (fail) throw Exception('Không có mạng');

    return HomeOverview(
      month: month ?? 8,
      year: year ?? 2026,
      currency: 'VND',
      totalIncome: 0,
      totalExpense: 0,
      netAmount: 0,
    );
  }
}

class _FakeWalletRepository implements WalletRepository {
  bool fail = false;

  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async {
    if (fail) throw Exception('Không có mạng');

    return const [Wallet(id: 'w-1', customerId: 'c1', name: 'Ví chính', balance: 1000)];
  }

  @override
  Future<Wallet> createWallet(CreateWalletRequest request) => throw UnimplementedError();
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) =>
      throw UnimplementedError();
  @override
  Future<void> deleteWallet(String id) => throw UnimplementedError();
}

void main() {
  group('HomeCubit', () {
    late _FakeHomeRepository repo;
    late HomeCubit cubit;
    late List<HomeState> seen;

    setUp(() {
      repo = _FakeHomeRepository();
      cubit = HomeCubit(repo);
      seen = [];
      cubit.stream.listen(seen.add);
    });

    tearDown(() => cubit.close());

    test('lần đầu có hiện vòng quay', () async {
      await cubit.load();
      await Future<void>.delayed(Duration.zero);

      expect(seen.whereType<HomeLoading>(), hasLength(1));
    });

    test('nạp lại khi đã có dữ liệu thì không quay về trạng thái đang tải', () async {
      await cubit.load();
      seen.clear();

      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(seen.whereType<HomeLoading>(), isEmpty,
          reason: 'đây chính là cái làm cả trang chớp sau khi đóng sheet');
      expect(seen.whereType<HomeLoaded>(), hasLength(1));
    });

    test('đổi tháng thì vẫn hiện vòng quay, vì số của tháng cũ là sai', () async {
      await cubit.load();
      seen.clear();

      await cubit.load(month: 7);
      await Future<void>.delayed(Duration.zero);

      expect(seen.whereType<HomeLoading>(), hasLength(1));
    });

    test('làm mới ngầm hỏng thì giữ dữ liệu cũ, không đá sang màn hình lỗi', () async {
      await cubit.load();
      seen.clear();
      repo.fail = true;

      await cubit.refresh();

      expect(seen.whereType<HomeError>(), isEmpty);
      expect(cubit.state, isA<HomeLoaded>());
    });

    test('lần đầu mà hỏng thì phải báo lỗi', () async {
      repo.fail = true;

      await cubit.load();

      expect(cubit.state, isA<HomeError>());
    });

    /// Bật/tắt "Không tính vào tổng" của một ví ghi thẳng xuống wallets_table mà không
    /// đi qua bất kỳ luồng nào gọi HomeCubit.refresh() — thiếu chỗ nghe này thì tổng số
    /// dư ở trang chủ đứng yên cho tới lần load() kế tiếp.
    test('nghe tín hiệu đổi dữ liệu (đổi ví) thì tự nạp lại tổng quan', () async {
      final signal = StreamController<void>.broadcast();
      addTearDown(signal.close);

      final reactiveCubit = HomeCubit(repo, localChanges: signal.stream);
      addTearDown(reactiveCubit.close);

      await reactiveCubit.load();
      final callsAfterLoad = repo.calls;

      signal.add(null);
      // Cubit gom tín hiệu trong 400ms rồi mới nạp — cùng cửa sổ với TransactionCubit.
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repo.calls, greaterThan(callsAfterLoad),
          reason: 'có tín hiệu đổi ví thì phải nạp lại tổng số dư');
    });

    test('chưa có gì để hiện thì bỏ qua tín hiệu đổi dữ liệu', () async {
      final signal = StreamController<void>.broadcast();
      addTearDown(signal.close);

      final reactiveCubit = HomeCubit(repo, localChanges: signal.stream);
      addTearDown(reactiveCubit.close);

      // Chưa gọi load() lần nào — state vẫn là HomeInitial.
      signal.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(reactiveCubit.state, isA<HomeInitial>());
    });
  });

  group('WalletCubit', () {
    late _FakeWalletRepository repo;
    late WalletCubit cubit;
    late List<WalletState> seen;

    setUp(() {
      repo = _FakeWalletRepository();
      cubit = WalletCubit(repo);
      seen = [];
      cubit.stream.listen(seen.add);
    });

    tearDown(() => cubit.close());

    test('nạp lại khi đã có ví thì không nháy trạng thái đang tải', () async {
      await cubit.loadWallets();
      seen.clear();

      await cubit.loadWallets();
      await Future<void>.delayed(Duration.zero);

      expect(seen.whereType<WalletLoading>(), isEmpty);
    });

    test('làm mới ngầm hỏng thì giữ danh sách cũ', () async {
      await cubit.loadWallets();
      repo.fail = true;

      await cubit.loadWallets();

      expect(cubit.state, isA<WalletLoaded>());
    });
  });
}
