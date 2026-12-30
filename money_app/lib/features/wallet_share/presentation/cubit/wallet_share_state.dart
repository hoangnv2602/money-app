part of 'wallet_share_cubit.dart';

abstract class WalletShareState extends Equatable {
  const WalletShareState();

  @override
  List<Object?> get props => [];
}

class WalletShareLoading extends WalletShareState {}

class WalletShareLoaded extends WalletShareState {
  final List<WalletShare> shares;

  /// Thao tác vừa rồi (đổi quyền, gỡ người) không thành.
  final String? actionError;

  const WalletShareLoaded(this.shares, {this.actionError});

  @override
  List<Object?> get props => [shares, actionError];
}

class WalletShareError extends WalletShareState {
  final String message;

  const WalletShareError(this.message);

  @override
  List<Object?> get props => [message];
}
