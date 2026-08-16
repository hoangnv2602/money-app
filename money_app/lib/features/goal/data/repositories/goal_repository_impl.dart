import '../../domain/entities/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasources/goal_remote_datasource.dart';

class GoalRepositoryImpl implements GoalRepository {
  final GoalRemoteDataSource _remoteDataSource;

  GoalRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Goal>> getGoals() => _remoteDataSource.getGoals();

  @override
  Future<Goal> createGoal(Map<String, dynamic> data) =>
      _remoteDataSource.createGoal(data);

  @override
  Future<Goal> updateGoal(String id, Map<String, dynamic> data) =>
      _remoteDataSource.updateGoal(id, data);

  @override
  Future<void> deleteGoal(String id) => _remoteDataSource.deleteGoal(id);
}
