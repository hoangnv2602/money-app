import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/create_wallet_request.dart';
import '../../domain/requests/update_wallet_request.dart';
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

  late final OfflineWriter _writer = OfflineWriter(outbox, () async => onQueued?.call());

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
  Future<Wallet> createWallet(CreateWalletRequest request) async {
    // Id sinh tại máy: ví phải tồn tại đầy đủ trong SQLite trước khi server biết tới nó.
    final withId = request.id != null
        ? request
        : CreateWalletRequest(
            id: _uuid.v4(),
            name: request.name,
            walletType: request.walletType,
            currency: request.currency,
            color: request.color,
            bankName: request.bankName,
            note: request.note,
            initialBalance: request.initialBalance,
            isDefault: request.isDefault,
            excludeFromTotal: request.excludeFromTotal,
            targetAmount: request.targetAmount,
            targetDate: request.targetDate,
          );
    final id = withId.id!;

    final wallet = Wallet(
      id: id,
      customerId: '',
      name: withId.name,
      balance: withId.initialBalance,
      initialBalance: withId.initialBalance,
      currency: withId.currency,
      color: withId.color,
      walletType: withId.walletType,
      bankName: withId.bankName,
      note: withId.note,
      isDefault: withId.isDefault,
      excludeFromTotal: withId.excludeFromTotal,
      createdAt: DateTime.now(),
      targetAmount: withId.targetAmount,
      targetDate: withId.targetDate,
    );

    await localDataSource.saveWallet(wallet, isSynced: false);

    await outbox.queueForSync(
      entityType: 'wallet',
      entityId: id,
      actionType: SyncActionType.create,
      payload: withId.toJson(),
    );

    unawaited(_flushQuietly());
    return wallet;
  }

  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) => _writer.write(
        entityType: 'wallet',
        entityId: id,
        action: SyncActionType.update,
        payload: request.toJson(),
        online: () async {
          final updated = await remoteDataSource.updateWallet(id, request);
          await localDataSource.saveWallet(updated);
          return updated;
        },
        offline: () async {
          final current = await localDataSource.getWallet(id);
          if (current == null) throw const AppException('Không tìm thấy ví trên máy này.');

          final updated = request.applyTo(current);
          await localDataSource.saveWallet(updated, isSynced: false);
          return (await _withComputedBalance([updated])).first;
        },
      );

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
