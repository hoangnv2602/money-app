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

  /// Tháng đang xem — ngân sách luôn gắn với một tháng cụ thể.
  final int month;
  final int year;

  const BudgetLoaded({
    required this.budgets,
    required this.month,
    required this.year,
  });

  /// Gom theo loại tiền: cộng hạn mức VND với USD là số vô nghĩa.
  Map<String, List<Budget>> get byCurrency {
    final map = <String, List<Budget>>{};
    for (final b in budgets) {
      map.putIfAbsent(b.currency, () => []).add(b);
    }
    return map;
  }

  @override
  List<Object?> get props => [budgets, month, year];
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

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  BudgetCubit(this._repository) : super(BudgetInitial());

  int get month => _month;
  int get year => _year;

  Future<void> loadBudgets({int? month, int? year}) async {
    emit(BudgetLoading());

    _month = month ?? _month;
    _year = year ?? _year;

    try {
      final budgets = await _repository.getBudgets(month: _month, year: _year);
      emit(BudgetLoaded(budgets: budgets, month: _month, year: _year));
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  /// Lùi/tiến một tháng; DateTime tự xử lý ranh giới năm.
  Future<void> shiftMonth(int delta) {
    final target = DateTime(_year, _month + delta, 1);
    return loadBudgets(month: target.month, year: target.year);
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