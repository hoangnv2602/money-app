import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';

part 'budget_state.dart';

class BudgetCubit extends SafeCubit<BudgetState> {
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
      emit(BudgetError(AppException.from(e).message));
    }
  }

  /// Lùi/tiến một tháng; DateTime tự xử lý ranh giới năm.
  Future<void> shiftMonth(int delta) {
    final target = DateTime(_year, _month + delta, 1);
    return loadBudgets(month: target.month, year: target.year);
  }

  /// Ném lại lỗi cho form xử lý: nuốt lỗi rồi emit BudgetError thì form đã đóng đi và
  /// người dùng mất phần vừa nhập, trong khi lỗi hay gặp nhất ở đây — trùng ngân sách
  /// cùng danh mục và tháng — là thứ họ sửa được ngay tại chỗ.
  Future<void> createBudget(CreateBudgetRequest request) async {
    await _repository.createBudget(request);
    await loadBudgets();
  }

  Future<void> updateBudget(String id, UpdateBudgetRequest request) async {
    await _repository.updateBudget(id, request);
    await loadBudgets();
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      emit(BudgetError(AppException.from(e).message));
    }
  }
}
