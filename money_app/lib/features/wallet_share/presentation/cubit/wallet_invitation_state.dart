part of 'wallet_invitation_cubit.dart';

abstract class WalletInvitationState extends Equatable {
  const WalletInvitationState();

  int get count => 0;

  @override
  List<Object?> get props => [];
}

class WalletInvitationLoading extends WalletInvitationState {}

class WalletInvitationLoaded extends WalletInvitationState {
  final List<WalletInvitation> invitations;

  /// Id lời mời đang gửi câu trả lời; khoá nút để không bấm chồng.
  final String? answering;
  final String? actionError;

  const WalletInvitationLoaded(this.invitations, {this.answering, this.actionError});

  @override
  int get count => invitations.length;

  @override
  List<Object?> get props => [invitations, answering, actionError];
}

class WalletInvitationError extends WalletInvitationState {
  final String message;

  /// Lời mời gửi theo email nên phải xác minh email rồi mới xem được.
  final bool needsEmailVerification;

  const WalletInvitationError(this.message, {this.needsEmailVerification = false});

  @override
  List<Object?> get props => [message, needsEmailVerification];
}
