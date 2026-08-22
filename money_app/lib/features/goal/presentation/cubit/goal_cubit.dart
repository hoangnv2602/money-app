import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../../domain/requests/create_goal_request.dart';
import '../../domain/requests/update_goal_request.dart';

part 'goal_state.dart';

class GoalCubit extends Cubit<GoalState> {
  final GoalRepository _repository;

  GoalCubit(this._repository) : super(GoalInitial());

  Future<void> loadGoals() async {
    emit(GoalLoading());
    try {
      emit(GoalLoaded(await _repository.getGoals()));
    } catch (e) {
      emit(GoalError(AppException.from(e).message));
    }
  }

  /// Ném lại lỗi cho form xử lý; danh sách chỉ nạp lại khi lưu thành công.
  Future<void> createGoal(CreateGoalRequest request) async {
    await _repository.createGoal(request);
    await loadGoals();
  }

  Future<void> updateGoal(String id, UpdateGoalRequest request) async {
    await _repository.updateGoal(id, request);
    await loadGoals();
  }

  Future<void> deleteGoal(String id) async {
    try {
      await _repository.deleteGoal(id);
      await loadGoals();
    } catch (e) {
      emit(GoalError(AppException.from(e).message));
    }
  }
}
