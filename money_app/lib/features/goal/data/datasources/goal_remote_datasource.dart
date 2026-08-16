import '../../../../core/network/api_service.dart';
import '../../domain/entities/goal.dart';

abstract class GoalRemoteDataSource {
  Future<List<Goal>> getGoals();
  Future<Goal> createGoal(Map<String, dynamic> data);
  Future<Goal> updateGoal(String id, Map<String, dynamic> data);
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
  Future<Goal> createGoal(Map<String, dynamic> data) async {
    final response = await _apiService.post('/goals', data: data);
    return Goal.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Goal> updateGoal(String id, Map<String, dynamic> data) async {
    final response = await _apiService.put('/goals/$id', data: data);
    return Goal.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteGoal(String id) async {
    await _apiService.delete('/goals/$id');
  }
}
