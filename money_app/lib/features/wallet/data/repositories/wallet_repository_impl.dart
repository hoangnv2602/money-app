import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';
import '../../../wallet/data/datasources/wallet_local_datasource.dart';

/// Đọc từ máy trước, gọi mạng sau.
class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  final WalletLocalDataSource localDataSource;
  final FinanceService financeService;
  final SyncDao outbox;

  /// Gọi sau khi xếp hàng xong, để thử gửi ngay nếu đang có mạng.
  final Future<void> Function()? onQueued;

  final Uuid _uuid = const Uuid();

  WalletRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.financeService,
    required this.outbox,
    this.onQueued,
  });

  @override
  Future<List<Wallet>> getWallets({
    String? customerId,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) await _refresh();

    final cached = await localDataSource.getWallets(customerId: customerId);

    if (cached.isNotEmpty) {
      // Không gọi mạng ở đây. Trước đây mỗi lượt đọc bắn thêm một lượt làm mới nền,
      // mà lượt làm mới ghi xuống SQLite lại bắn sự kiện đổi dữ liệu -> màn hình đọc
      // lại -> làm mới lần nữa: vòng lặp vô tận. Việc kéo dữ liệu về nay là của
      // SyncEngine, đọc chỉ là đọc.
      return _withComputedBalance(cached);
    }

    // Chưa có gì trong máy thì phải chờ mạng. Mạng cũng hỏng thì để lỗi nổi lên: nuốt
    // đi là màn hình hiện "Chưa có ví nào" — sai sự thật, và giấu luôn lỗi thật (đây
    // chính là cách một lỗi parse JSON từng bị che mất).
    await _refresh();
    return _withComputedBalance(
      await localDataSource.getWallets(customerId: customerId),
    );
  }

  /// Số dư là số **tính ra** từ số dư ban đầu cộng giao dịch trong máy, không phải con
  /// số server gửi kèm. Lấy số của server thì ngay khi người dùng ghi một giao dịch lúc
  /// không có mạng, số dư đứng im và lệch với chính danh sách giao dịch ngay bên dưới.
  Future<List<Wallet>> _withComputedBalance(List<Wallet> wallets) async {
    if (wallets.isEmpty) return wallets;

    final balances = await financeService.allWalletBalances();

    return [
      for (final wallet in wallets)
        wallet.copyWith(balance: balances[wallet.id] ?? wallet.balance),
    ];
  }

  Future<void> _refresh() async {
    // Server tự lọc theo chủ token; customerId chỉ dùng cho cache cục bộ.
    final wallets = await remoteDataSource.getWallets();
    await localDataSource.saveWallets(wallets);
  }

  @override
  Future<Wallet> createWallet(Map<String, dynamic> data) async {
    final id = data['id'] as String? ?? _uuid.v4();

    final wallet = Wallet(
      id: id,
      customerId: data['customerId'] as String? ?? '',
      name: data['name'] as String,
      balance: (data['initialBalance'] as num?)?.toDouble() ?? 0,
      initialBalance: (data['initialBalance'] as num?)?.toDouble() ?? 0,
      currency: data['currency'] as String? ?? 'VND',
      color: data['color'] as String? ?? '#2563EB',
      walletType: data['walletType'] as int? ?? 1,
      bankName: data['bankName'] as String?,
      isDefault: data['isDefault'] as bool? ?? false,
      excludeFromTotal: data['excludeFromTotal'] as bool? ?? false,
      createdAt: DateTime.now(),
    );

    await localDataSource.saveWallet(wallet, isSynced: false);

    await outbox.queueForSync(
      entityType: 'wallet',
      entityId: id,
      actionType: SyncActionType.create,
      payload: {
        'id': id,
        'name': wallet.name,
        'currency': wallet.currency,
        'walletType': wallet.walletType,
        'bankName': wallet.bankName,
        'initialBalance': wallet.initialBalance,
        'color': wallet.color,
        'isDefault': wallet.isDefault,
        'excludeFromTotal': wallet.excludeFromTotal,
      },
    );

    unawaited(_flushQuietly());
    return wallet;
  }

  @override
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data) async {
    final updated = await remoteDataSource.updateWallet(id, data);
    await localDataSource.saveWallet(updated);
    return updated;
  }

  @override
  Future<void> deleteWallet(String id) async {
    await localDataSource.deleteWallet(id);

    await outbox.queueForSync(
      entityType: 'wallet',
      entityId: id,
      actionType: SyncActionType.delete,
      payload: const {},
    );

    unawaited(_flushQuietly());
  }

  Future<void> _flushQuietly() async {
    try {
      await onQueued?.call();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }
}
