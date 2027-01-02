import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_transaction_repository.dart';
import '../../domain/requests/create_recurring_transaction_request.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';

part 'recurring_transaction_state.dart';

class RecurringTransactionCubit extends SafeCubit<RecurringTransactionState> {
  final RecurringTransactionRepository _repository;

  RecurringTransactionCubit(this._repository) : super(RecurringTransactionInitial());

  Future<void> loadRecurringTransactions() async {
    if (state is! RecurringTransactionLoaded) emit(RecurringTransactionLoading());
    try {
      if (state is! RecurringTransactionLoaded) {
        if (await _repository.getSavedRecurringTransactions() case final saved?) {
          emit(RecurringTransactionLoaded(recurringTransactions: saved));
        }
      }
      final recurring = await _repository.getRecurringTransactions();
      emit(RecurringTransactionLoaded(recurringTransactions: recurring));
    } catch (e) {
      emit(RecurringTransactionError(AppException.from(e).message));
    }
  }

  /// Ném lại lỗi cho form xử lý: nuốt vào state thì form đóng mất và người dùng
  /// tưởng đã lưu xong.
  Future<void> createRecurringTransaction(CreateRecurringTransactionRequest request) async {
    await _repository.createRecurringTransaction(request);
    await loadRecurringTransactions();
  }

  Future<void> updateRecurringTransaction(String id, UpdateRecurringTransactionRequest request) async {
    await _repository.updateRecurringTransaction(id, request);
    await loadRecurringTransactions();
  }

  Future<void> billPaid(RecurringTransaction bill) async {
    await _repository.markBillPaid(bill.id, bill.nextOccurrence);
    await loadRecurringTransactions();
  }

  Future<void> deleteRecurringTransaction(String id) async {
    try {
      await _repository.deleteRecurringTransaction(id);
      await loadRecurringTransactions();
    } catch (e) {
      emit(RecurringTransactionError(AppException.from(e).message));
    }
  }
}
