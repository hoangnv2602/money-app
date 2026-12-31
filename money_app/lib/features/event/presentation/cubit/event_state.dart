part of 'event_cubit.dart';

/// Đã thu/đã chi theo từng loại tiền.
typedef EventTotals = Map<String, ({double income, double expense})>;

abstract class EventState extends Equatable {
  const EventState();

  @override
  List<Object?> get props => [];
}

class EventLoading extends EventState {}

class EventLoaded extends EventState {
  final List<Event> events;
  final Map<String, EventTotals> totals;

  const EventLoaded(this.events, this.totals);

  @override
  List<Object?> get props => [events, totals];
}

class EventError extends EventState {
  final String message;

  const EventError(this.message);

  @override
  List<Object?> get props => [message];
}
