import '../entities/goal.dart';

abstract class GoalRepository {
  Future<List<Goal>> getGoals();
  Future<Goal> createGoal(Map<String, dynamic> data);
  Future<Goal> updateGoal(String id, Map<String, dynamic> data);
  Future<void> deleteGoal(String id);
}
