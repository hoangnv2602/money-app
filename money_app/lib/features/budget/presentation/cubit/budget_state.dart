part of 'budget_cubit.dart';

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
