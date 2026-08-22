import '../../../../core/network/api_service.dart';
import '../../domain/entities/goal.dart';
import '../../domain/requests/create_goal_request.dart';
import '../../domain/requests/update_goal_request.dart';

abstract class GoalRemoteDataSource {
  Future<List<Goal>> getGoals();
  Future<Goal> createGoal(CreateGoalRequest request);
  Future<Goal> updateGoal(String id, UpdateGoalRequest request);
  Future<void> deleteGoal(String id);
}

class GoalRemoteDataSourceImpl implements GoalRemoteDataSource {
  final ApiService _apiService;

  GoalRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Goal>> getGoals() async {
    final response = await _apiService.get('/goals');
    final list = response.data as List<dynamic>;
    return list.map((e) => Goal.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Goal> createGoal(CreateGoalRequest request) async {
    final response = await _apiService.post('/goals', data: request.toJson());
    return Goal.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Goal> updateGoal(String id, UpdateGoalRequest request) async {
    final response = await _apiService.put('/goals/$id', data: request.toJson());
    return Goal.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteGoal(String id) async {
    await _apiService.delete('/goals/$id');
  }
}
