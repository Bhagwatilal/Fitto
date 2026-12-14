import '../entities/fitto_entities.dart';
import '../repositories/fitto_repositories.dart';

class GetDashboardDataUseCase {
  final FitnessRepository repository;
  GetDashboardDataUseCase(this.repository);

  Future<Map<String, dynamic>> execute() async {
    return await repository.getDashboardData();
  }
}

class GetWorkoutsUseCase {
  final WorkoutRepository repository;
  GetWorkoutsUseCase(this.repository);

  Future<List<WorkoutEntity>> execute({String? category}) async {
    return await repository.getWorkouts(category: category);
  }
}

class GetWorkoutDetailsUseCase {
  final WorkoutRepository repository;
  GetWorkoutDetailsUseCase(this.repository);

  Future<WorkoutEntity?> execute(String id) async {
    return await repository.getWorkoutById(id);
  }
}

class GetNutritionDataUseCase {
  final NutritionRepository repository;
  GetNutritionDataUseCase(this.repository);

  Future<Map<String, dynamic>> execute() async {
    return await repository.getDailyNutrition();
  }

  Future<List<MealEntity>> getMeals({String? category}) async {
    return await repository.getMeals(category: category);
  }
}

class GetActivityDataUseCase {
  final ActivityRepository repository;
  GetActivityDataUseCase(this.repository);

  Future<Map<String, dynamic>> execute(DateTime date) async {
    return await repository.getActivitySummary(date);
  }

  Future<List<ActivityItemEntity>> getTimeline(DateTime date) async {
    return await repository.getDailyActivities(date);
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    return await repository.getActivityHistory();
  }
}

class GetShopDataUseCase {
  final ShopRepository repository;
  GetShopDataUseCase(this.repository);

  Future<List<ProductEntity>> execute({String? category}) async {
    return await repository.getProducts(category: category);
  }

  Future<ProductEntity?> getProduct(String id) async {
    return await repository.getProductById(id);
  }
}

class GetUserProfileUseCase {
  final FitnessRepository repository;
  GetUserProfileUseCase(this.repository);

  Future<UserEntity> execute() async {
    return await repository.getUserProfile();
  }
}
