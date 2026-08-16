import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_repository.dart';

// State
abstract class RecurringState extends Equatable {
  const RecurringState();

  @override
  List<Object?> get props => [];
}

class RecurringInitial extends RecurringState {}

class RecurringLoading extends RecurringState {}

class RecurringLoaded extends RecurringState {
  final List<RecurringTransaction> recurringTransactions;

  const RecurringLoaded({required this.recurringTransactions});

  @override
  List<Object?> get props => [recurringTransactions];
}

class RecurringError extends RecurringState {
  final String message;

  const RecurringError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class RecurringCubit extends Cubit<RecurringState> {
  final RecurringRepository _repository;

  RecurringCubit(this._repository) : super(RecurringInitial());

  Future<void> loadRecurringTransactions() async {
    emit(RecurringLoading());
    try {
      final recurring = await _repository.getRecurringTransactions();
      emit(RecurringLoaded(recurringTransactions: recurring));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  /// Ném lại lỗi cho form xử lý: nuốt vào state thì form đóng mất và người dùng
  /// tưởng đã lưu xong.
  Future<void> createRecurringTransaction(Map<String, dynamic> data) async {
    await _repository.createRecurringTransaction(data);
    await loadRecurringTransactions();
  }

  Future<void> updateRecurringTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    await _repository.updateRecurringTransaction(id, data);
    await loadRecurringTransactions();
  }

  Future<void> deleteRecurringTransaction(String id) async {
    try {
      await _repository.deleteRecurringTransaction(id);
      await loadRecurringTransactions();
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }
}