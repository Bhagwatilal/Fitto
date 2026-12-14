import '../entities/fitto_entities.dart';

abstract class FitnessRepository {
  Future<UserEntity> getUserProfile();
  Future<Map<String, dynamic>> getDashboardData();
  Future<Map<String, dynamic>> getProgressData();
  Future<bool> updateUserGoal(String goal);
}

abstract class WorkoutRepository {
  Future<List<WorkoutEntity>> getWorkouts({String? category});
  Future<WorkoutEntity?> getWorkoutById(String id);
  Future<bool> completeWorkout(String workoutId, int calories, int durationSeconds);
}

abstract class NutritionRepository {
  Future<Map<String, dynamic>> getDailyNutrition();
  Future<List<MealEntity>> getMeals({String? category});
  Future<MealEntity?> getMealDetails(String id);
  Future<bool> logMeal(String mealId);
}

abstract class ActivityRepository {
  Future<Map<String, dynamic>> getActivitySummary(DateTime date);
  Future<List<ActivityItemEntity>> getDailyActivities(DateTime date);
  Future<List<Map<String, dynamic>>> getActivityHistory();
}

abstract class ShopRepository {
  Future<List<ProductEntity>> getProducts({String? category});
  Future<ProductEntity?> getProductById(String id);
  Future<bool> addToCart(String productId, int quantity);
}
