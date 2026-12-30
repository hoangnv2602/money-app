import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/wallet_share.dart';
import '../../domain/repositories/wallet_share_repository.dart';
import '../../domain/requests/create_wallet_share_request.dart';
import '../../domain/requests/update_wallet_share_request.dart';

part 'wallet_share_state.dart';

/// Danh sách người dùng chung một ví, dành cho chủ ví.
class WalletShareCubit extends SafeCubit<WalletShareState> {
  final WalletShareRepository _repository;
  final String walletId;

  WalletShareCubit(this._repository, this.walletId) : super(WalletShareLoading());

  Future<void> load() async {
    if (state is! WalletShareLoaded) emit(WalletShareLoading());
    try {
      emit(WalletShareLoaded(await _repository.getShares(walletId)));
    } catch (e) {
      emit(WalletShareError(AppException.from(e).message));
    }
  }

  /// Ném lỗi ra cho form hiện ngay dưới ô email.
  Future<void> invite(CreateWalletShareRequest request) async {
    await _repository.invite(walletId, request);
    await load();
  }

  Future<void> updatePermission(String shareId, WalletSharePermission permission) =>
      _change(() => _repository.updatePermission(
          shareId, UpdateWalletShareRequest(permission: permission)));

  Future<void> remove(String shareId) => _change(() => _repository.removeShare(shareId));

  Future<void> _change(Future<void> Function() action) async {
    final current = state;
    try {
      await action();
      await load();
    } catch (e) {
      // Giữ danh sách, chỉ báo thao tác vừa rồi không thành.
      if (current is WalletShareLoaded) {
        emit(WalletShareLoaded(current.shares, actionError: AppException.from(e).message));
      }
    }
  }
}
