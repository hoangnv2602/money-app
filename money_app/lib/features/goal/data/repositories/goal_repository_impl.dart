import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasources/goal_remote_datasource.dart';
import '../../domain/requests/create_goal_request.dart';
import '../../domain/requests/update_goal_request.dart';

class GoalRepositoryImpl implements GoalRepository {
  final GoalRemoteDataSource _remoteDataSource;

  GoalRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Goal>> getGoals() => _remoteDataSource.getGoals();

  @override
  Future<Goal> createGoal(CreateGoalRequest request) =>
      _remoteDataSource.createGoal(request);

  @override
  Future<Goal> updateGoal(String id, UpdateGoalRequest request) =>
      _remoteDataSource.updateGoal(id, request);

  @override
  Future<void> deleteGoal(String id) => _remoteDataSource.deleteGoal(id);
}
