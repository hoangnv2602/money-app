import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';

// State
abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final List<Wallet> wallets;
  final double totalBalance;

  const WalletLoaded({
    required this.wallets,
    required this.totalBalance,
  });

  @override
  List<Object?> get props => [wallets, totalBalance];
}

class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class WalletCubit extends Cubit<WalletState> {
  final WalletRepository _repository;

  WalletCubit(this._repository) : super(WalletInitial());

  Future<void> loadWallets({String? customerId, bool forceRefresh = false}) async {
    emit(WalletLoading());
    try {
      final wallets = await _repository.getWallets(customerId: customerId, forceRefresh: forceRefresh);
      final total = wallets.fold<double>(
        0,
        (sum, wallet) => sum + wallet.balance,
      );
      emit(WalletLoaded(wallets: wallets, totalBalance: total));
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> createWallet(Map<String, dynamic> data) async {
    try {
      await _repository.createWallet(data);
      await loadWallets(customerId: data['customerId'] as String?);
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> updateWallet(String id, Map<String, dynamic> data) async {
    try {
      await _repository.updateWallet(id, data);
      await loadWallets();
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> deleteWallet(String id) async {
    try {
      await _repository.deleteWallet(id);
      await loadWallets();
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }
}