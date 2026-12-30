part of 'wallet_cubit.dart';

abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  /// Ví của mình. Màn nào cũng dùng danh sách này trừ khi thật sự cần cả ví dùng chung:
  /// chuyển tiền, định kỳ, ngân sách, tổng tài sản đều chỉ dành cho ví của mình.
  final List<Wallet> wallets;

  /// Ví người khác chia sẻ cho mình.
  final List<Wallet> sharedWallets;

  final double totalBalance;

  const WalletLoaded({
    required this.wallets,
    required this.totalBalance,
    this.sharedWallets = const [],
  });

  List<Wallet> get allWallets => [...wallets, ...sharedWallets];

  @override
  List<Object?> get props => [wallets, sharedWallets, totalBalance];
}

class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}
