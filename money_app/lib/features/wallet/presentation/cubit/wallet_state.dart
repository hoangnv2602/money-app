part of 'wallet_cubit.dart';

abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  /// Ví của mình, đang dùng. Màn nào cũng dùng danh sách này trừ khi thật sự cần cả ví dùng chung:
  /// chuyển tiền, định kỳ, ngân sách, tổng tài sản đều chỉ dành cho ví của mình.
  final List<Wallet> wallets;

  /// Ví của mình đã lưu trữ: không ghi thêm vào nữa, nhưng giao dịch cũ vẫn nằm trong sổ và
  /// báo cáo nên vẫn phải tra được tên và loại tiền.
  final List<Wallet> archivedWallets;

  /// Ví người khác chia sẻ cho mình.
  final List<Wallet> sharedWallets;

  final double totalBalance;

  const WalletLoaded({
    required this.wallets,
    required this.totalBalance,
    this.archivedWallets = const [],
    this.sharedWallets = const [],
  });

  List<Wallet> get ownWallets => [...wallets, ...archivedWallets];

  List<Wallet> get allWallets => [...wallets, ...sharedWallets, ...archivedWallets];

  @override
  List<Object?> get props => [wallets, archivedWallets, sharedWallets, totalBalance];
}

class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}
