part of 'reminder_cubit.dart';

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
