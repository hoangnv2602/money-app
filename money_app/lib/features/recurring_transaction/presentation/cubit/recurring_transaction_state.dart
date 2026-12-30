part of 'recurring_transaction_cubit.dart';

abstract class RecurringTransactionState extends Equatable {
  const RecurringTransactionState();

  @override
  List<Object?> get props => [];
}

class RecurringTransactionInitial extends RecurringTransactionState {}

class RecurringTransactionLoading extends RecurringTransactionState {}

class RecurringTransactionLoaded extends RecurringTransactionState {
  final List<RecurringTransaction> recurringTransactions;

  const RecurringTransactionLoaded({required this.recurringTransactions});

  @override
  List<Object?> get props => [recurringTransactions];
}

class RecurringTransactionError extends RecurringTransactionState {
  final String message;

  const RecurringTransactionError(this.message);

  @override
  List<Object?> get props => [message];
}
