import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';

// State
abstract class BudgetState extends Equatable {
  const BudgetState();

  @override
  List<Object?> get props => [];
}

class BudgetInitial extends BudgetState {}

class BudgetLoading extends BudgetState {}

class BudgetLoaded extends BudgetState {
  final List<Budget> budgets;

  const BudgetLoaded({required this.budgets});

  @override
  List<Object?> get props => [budgets];
}

class BudgetError extends BudgetState {
  final String message;

  const BudgetError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class BudgetCubit extends Cubit<BudgetState> {
  final BudgetRepository _repository;

  BudgetCubit(this._repository) : super(BudgetInitial());

  Future<void> loadBudgets({int? month, int? year}) async {
    emit(BudgetLoading());
    try {
      final budgets = await _repository.getBudgets(month: month, year: year);
      emit(BudgetLoaded(budgets: budgets));
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  Future<void> createBudget(Map<String, dynamic> data) async {
    try {
      await _repository.createBudget(data);
      await loadBudgets();
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  Future<void> updateBudget(String id, Map<String, dynamic> data) async {
    try {
      await _repository.updateBudget(id, data);
      await loadBudgets();
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }
}