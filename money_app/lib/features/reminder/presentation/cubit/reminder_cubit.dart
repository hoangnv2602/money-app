import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';

abstract class ReminderState extends Equatable {
  const ReminderState();

  @override
  List<Object?> get props => [];
}

class ReminderInitial extends ReminderState {}

class ReminderLoading extends ReminderState {}

class ReminderLoaded extends ReminderState {
  final List<Reminder> reminders;

  const ReminderLoaded(this.reminders);

  /// Việc còn phải làm — server đã xếp nhóm này lên đầu.
  List<Reminder> get pending => reminders.where((r) => r.isPending).toList();

  List<Reminder> get done => reminders.where((r) => !r.isPending).toList();

  @override
  List<Object?> get props => [reminders];
}

class ReminderError extends ReminderState {
  final String message;

  const ReminderError(this.message);

  @override
  List<Object?> get props => [message];
}

class ReminderCubit extends Cubit<ReminderState> {
  final ReminderRepository _repository;

  ReminderCubit(this._repository) : super(ReminderInitial());

  Future<void> loadReminders() async {
    emit(ReminderLoading());
    try {
      emit(ReminderLoaded(await _repository.getReminders()));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  /// Ném lại lỗi cho form xử lý; danh sách chỉ nạp lại khi lưu thành công.
  Future<void> createReminder(Map<String, dynamic> data) async {
    await _repository.createReminder(data);
    await loadReminders();
  }

  Future<void> updateReminder(String id, Map<String, dynamic> data) async {
    await _repository.updateReminder(id, data);
    await loadReminders();
  }

  /// Đánh dấu xong / bỏ đánh dấu ngay trên danh sách.
  Future<void> toggleDone(Reminder reminder) async {
    try {
      await _repository.updateReminder(reminder.id, {'isSent': !reminder.isSent});
      await loadReminders();
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      await _repository.deleteReminder(id);
      await loadReminders();
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }
}
