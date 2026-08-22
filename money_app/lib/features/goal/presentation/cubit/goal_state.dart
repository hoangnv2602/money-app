part of 'goal_cubit.dart';

abstract class GoalState extends Equatable {
  const GoalState();

  @override
  List<Object?> get props => [];
}

class GoalInitial extends GoalState {}

class GoalLoading extends GoalState {}

class GoalLoaded extends GoalState {
  final List<Goal> goals;

  const GoalLoaded(this.goals);

  /// Mục tiêu còn theo đuổi — dùng cho phần tóm tắt ở đầu màn hình.
  List<Goal> get inProgress => goals.where((g) => g.status == 1).toList();

  @override
  List<Object?> get props => [goals];
}

class GoalError extends GoalState {
  final String message;

  const GoalError(this.message);

  @override
  List<Object?> get props => [message];
}
