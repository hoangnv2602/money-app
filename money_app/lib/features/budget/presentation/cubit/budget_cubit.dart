import 'dart:async';

import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';

part 'budget_state.dart';

class BudgetCubit extends SafeCubit<BudgetState> {
  final BudgetRepository _repository;

  int _month = MonthStart.of(DateTime.now()).month;
  int _year = MonthStart.of(DateTime.now()).year;

  StreamSubscription<void>? _localChangesSub;
  Timer? _localChangesDebounce;

  static const Duration _localChangesWindow = Duration(milliseconds: 400);

  /// [localChanges] bắn khi giao dịch, ví hoặc ngân sách trong máy đổi. Màn ngân sách nằm
  /// trong `IndexedStack` nên không dựng lại khi quay về — không nghe thì ghi thêm một
  /// khoản chi xong, số đã tiêu vẫn đứng yên.
  BudgetCubit(this._repository, {Stream<void>? localChanges}) : super(BudgetInitial()) {
    _localChangesSub = localChanges?.listen((_) {
      _localChangesDebounce?.cancel();
      _localChangesDebounce = Timer(_localChangesWindow, () {
        if (state is BudgetLoaded) loadBudgets();
      });
    });
  }

  @override
  Future<void> close() {
    _localChangesDebounce?.cancel();
    _localChangesSub?.cancel();
    return super.close();
  }

  int get month => _month;
  int get year => _year;

  Future<void> loadBudgets({int? month, int? year}) async {
    final changedPeriod =
        (month != null && month != _month) || (year != null && year != _year);

    _month = month ?? _month;
    _year = year ?? _year;

    // Chỉ hiện vòng quay khi chưa có gì để hiện; nạp lại ngầm mà xoá sạch màn hình thì
    // mỗi lần ghi giao dịch là một lần chớp.
    if (state is! BudgetLoaded || changedPeriod) emit(BudgetLoading());

    try {
      // Cả tháng chứ không lấy một ngày làm mốc: kỳ tuần hoặc tuỳ chỉnh có thể nằm trọn
      // trong tháng mà không chứa ngày 15, lọc theo mốc là chúng biến mất.
      final budgets = await _repository.getBudgetsInRange(
        DateTime(_year, _month, MonthStart.day),
        DateTime(_year, _month + 1, MonthStart.day - 1),
      );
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
