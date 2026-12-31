import 'dart:async';
import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_log.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/requests/create_wallet_request.dart';
import '../../domain/requests/update_wallet_request.dart';
import '../../domain/repositories/wallet_repository.dart';

part 'wallet_state.dart';

class WalletCubit extends SafeCubit<WalletState> {
  final WalletRepository _repository;

  StreamSubscription<void>? _localChangesSub;

  /// Đang lưu thứ tự mới, từng ví một. Đọc lại giữa chừng là danh sách nhảy lung tung.
  bool _reordering = false;

  /// [localChanges] bắn sau mỗi lượt đồng bộ; nghe được vì đọc nay là đọc thuần.
  WalletCubit(this._repository, {Stream<void>? localChanges})
      : super(WalletInitial()) {
    _localChangesSub = localChanges?.listen((_) {
      if (state is WalletLoaded && !_reordering) loadWallets();
    });
  }

  @override
  Future<void> close() {
    _localChangesSub?.cancel();
    return super.close();
  }

  Future<void> loadWallets({String? customerId, bool forceRefresh = false}) async {
    final previous = state;

    // Đã có danh sách thì giữ nguyên trên màn hình trong lúc nạp lại — cùng lý do như
    // HomeCubit: chớp trắng sau mỗi thao tác nhỏ.
    if (previous is! WalletLoaded) emit(WalletLoading());

    try {
      final all = await _repository.getWallets(customerId: customerId, forceRefresh: forceRefresh);
      final wallets = all.where((w) => !w.isShared && w.isActive).toList();
      final total = wallets.fold<double>(
        0,
        (sum, wallet) => sum + wallet.balance,
      );
      emit(WalletLoaded(
        wallets: wallets,
        archivedWallets: all.where((w) => !w.isShared && !w.isActive).toList(),
        sharedWallets: all.where((w) => w.isShared).toList(),
        totalBalance: total,
      ));
    } catch (e) {
      // Giữ danh sách cũ nếu đang có: lượt làm mới ngầm hỏng không đáng để đá người
      // dùng sang màn hình lỗi.
      if (previous is WalletLoaded) {
        emit(previous);
        return;
      }

      emit(WalletError(AppException.from(e).message));
    }
  }

  Future<void> createWallet(CreateWalletRequest request) async {
    try {
      await _repository.createWallet(request);
      await loadWallets();
    } catch (e) {
      emit(WalletError(AppException.from(e).message));
    }
  }

  Future<void> updateWallet(String id, UpdateWalletRequest request) async {
    try {
      await _repository.updateWallet(id, request);
      await loadWallets();
    } catch (e) {
      emit(WalletError(AppException.from(e).message));
    }
  }

  /// Lưu thứ tự mới của các ví đang dùng. Chỉ gửi những ví thật sự đổi chỗ.
  Future<void> reorderWallets(List<Wallet> ordered) async {
    final current = state;
    if (current is! WalletLoaded || _reordering) return;

    _reordering = true;
    emit(WalletLoaded(
      wallets: ordered,
      archivedWallets: current.archivedWallets,
      sharedWallets: current.sharedWallets,
      totalBalance: current.totalBalance,
    ));
    try {
      for (final (index, wallet) in ordered.indexed) {
        if (wallet.sortOrder == index) continue;
        await _repository.updateWallet(wallet.id, UpdateWalletRequest(sortOrder: index));
      }
    } catch (e) {
      AppLog.error('Không lưu được thứ tự ví', e);
    }
    _reordering = false;
    await loadWallets();
  }

  Future<void> deleteWallet(String id) async {
    try {
      await _repository.deleteWallet(id);
      await loadWallets();
    } catch (e) {
      emit(WalletError(AppException.from(e).message));
    }
  }
}
