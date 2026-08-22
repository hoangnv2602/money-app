import '../entities/goal.dart';
import '../requests/create_goal_request.dart';
import '../requests/update_goal_request.dart';

abstract class GoalRepository {
  Future<List<Goal>> getGoals();
  Future<Goal> createGoal(CreateGoalRequest request);
  Future<Goal> updateGoal(String id, UpdateGoalRequest request);
  Future<void> deleteGoal(String id);
}
