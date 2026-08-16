import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';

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

class GoalCubit extends Cubit<GoalState> {
  final GoalRepository _repository;

  GoalCubit(this._repository) : super(GoalInitial());

  Future<void> loadGoals() async {
    emit(GoalLoading());
    try {
      emit(GoalLoaded(await _repository.getGoals()));
    } catch (e) {
      emit(GoalError(e.toString()));
    }
  }

  /// Ném lại lỗi cho form xử lý; danh sách chỉ nạp lại khi lưu thành công.
  Future<void> createGoal(Map<String, dynamic> data) async {
    await _repository.createGoal(data);
    await loadGoals();
  }

  Future<void> updateGoal(String id, Map<String, dynamic> data) async {
    await _repository.updateGoal(id, data);
    await loadGoals();
  }

  Future<void> deleteGoal(String id) async {
    try {
      await _repository.deleteGoal(id);
      await loadGoals();
    } catch (e) {
      emit(GoalError(e.toString()));
    }
  }
}
