import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/wallet_invitation.dart';
import '../../domain/repositories/wallet_share_repository.dart';

part 'wallet_invitation_state.dart';

/// Lời mời đang chờ mình trả lời. Dùng chung một bản cho dấu báo ở thanh dưới, mục trong
/// tab Tài khoản và màn danh sách, để trả lời xong là cả ba cùng đổi.
class WalletInvitationCubit extends SafeCubit<WalletInvitationState> {
  final WalletShareRepository _repository;

  WalletInvitationCubit(this._repository) : super(WalletInvitationLoading());

  /// Vừa vào app: người đăng nhập trước trên máy này có thể là người khác.
  Future<void> start() {
    emit(WalletInvitationLoading());
    return load();
  }

  Future<void> load() async {
    final current = state;
    try {
      emit(WalletInvitationLoaded(await _repository.getInvitations()));
    } catch (e) {
      final error = AppException.from(e);
      emit(current is WalletInvitationLoaded && !error.isEmailNotVerified
          ? WalletInvitationLoaded(current.invitations, actionError: error.message)
          : WalletInvitationError(error.message,
              needsEmailVerification: error.isEmailNotVerified));
    }
  }

  Future<void> accept(String id) => _answer(id, _repository.accept);

  Future<void> decline(String id) => _answer(id, _repository.decline);

  Future<void> _answer(String id, Future<void> Function(String) action) async {
    final current = state;
    if (current is! WalletInvitationLoaded || current.answering != null) return;

    emit(WalletInvitationLoaded(current.invitations, answering: id));
    try {
      await action(id);
      emit(WalletInvitationLoaded(
          current.invitations.where((i) => i.id != id).toList()));
    } catch (e) {
      emit(WalletInvitationLoaded(current.invitations,
          actionError: AppException.from(e).message));
    }
  }
}
