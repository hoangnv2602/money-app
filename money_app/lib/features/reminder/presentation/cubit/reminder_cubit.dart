import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/requests/create_reminder_request.dart';
import '../../domain/requests/update_reminder_request.dart';

part 'reminder_state.dart';

class ReminderCubit extends SafeCubit<ReminderState> {
  final ReminderRepository _repository;

  ReminderCubit(this._repository) : super(ReminderInitial());

  Future<void> loadReminders() async {
    if (state is! ReminderLoaded) emit(ReminderLoading());
    try {
      if (state is! ReminderLoaded) {
        if (await _repository.getSavedReminders() case final saved?) emit(ReminderLoaded(saved));
      }
      emit(ReminderLoaded(await _repository.getReminders()));
    } catch (e) {
      emit(ReminderError(AppException.from(e).message));
    }
  }

  /// Ném lại lỗi cho form xử lý; danh sách chỉ nạp lại khi lưu thành công.
  Future<void> createReminder(CreateReminderRequest request) async {
    await _repository.createReminder(request);
    await loadReminders();
  }

  Future<void> updateReminder(String id, UpdateReminderRequest request) async {
    await _repository.updateReminder(id, request);
    await loadReminders();
  }

  /// Đánh dấu xong / bỏ đánh dấu ngay trên danh sách.
  Future<void> toggleDone(Reminder reminder) async {
    try {
      await _repository.updateReminder(
        reminder.id,
        UpdateReminderRequest(isSent: !reminder.isSent),
      );
      await loadReminders();
    } catch (e) {
      emit(ReminderError(AppException.from(e).message));
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      await _repository.deleteReminder(id);
      await loadReminders();
    } catch (e) {
      emit(ReminderError(AppException.from(e).message));
    }
  }
}
