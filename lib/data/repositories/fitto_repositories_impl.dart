import '../../domain/entities/fitto_entities.dart';
import '../../domain/repositories/fitto_repositories.dart';
import '../datasources/local/mock_data_source.dart';

class FitnessRepositoryImpl implements FitnessRepository {
  @override
  Future<UserEntity> getUserProfile() async {
    return MockDataSource.currentUser;
  }

  @override
  Future<Map<String, dynamic>> getDashboardData() async {
    return {
      'user': MockDataSource.currentUser,
      'todayGoalPercentage': 0.60,
      'steps': 7532,
      'targetSteps': 10000,
      'calories': 320,
      'targetCalories': 500,
      'activeMinutes': 45,
      'targetActiveMinutes': 60,
      'recommendedWorkouts': MockDataSource.allWorkouts,
    };
  }

  @override
  Future<Map<String, dynamic>> getProgressData() async {
    return {
      'weeklyProgress': 0.60,
      'steps': 7532,
      'targetSteps': 10000,
      'calories': 320,
      'targetCalories': 500,
      'activeTime': 45,
      'targetActiveTime': 60,
      'workoutsCompleted': 3,
      'targetWorkouts': 5,
      'dailySteps': [
        {'day': 'Mon', 'value': 7000},
        {'day': 'Tue', 'value': 9800},
        {'day': 'Wed', 'value': 9800},
        {'day': 'Thu', 'value': 6500},
        {'day': 'Fri', 'value': 12000},
        {'day': 'Sat', 'value': 6000},
        {'day': 'Sun', 'value': 7800},
      ],
    };
  }

  @override
  Future<bool> updateUserGoal(String goal) async {
    return true;
  }
}

class WorkoutRepositoryImpl implements WorkoutRepository {
  @override
  Future<List<WorkoutEntity>> getWorkouts({String? category}) async {
    if (category == null || category == 'All') {
      return MockDataSource.allWorkouts;
    }
    return MockDataSource.allWorkouts
        .where((w) => w.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  @override
  Future<WorkoutEntity?> getWorkoutById(String idOrTitle) async {
    final query = idOrTitle.trim().toLowerCase();
    if (query.isEmpty) {
      return MockDataSource.fullBodyWorkout;
    }
    try {
      return MockDataSource.allWorkouts.firstWhere((w) {
        final wId = w.id.toLowerCase();
        final wTitle = w.title.toLowerCase();
        final wCat = w.category.toLowerCase();
        return wId == query ||
            wTitle == query ||
            wTitle.contains(query) ||
            query.contains(wTitle) ||
            wCat == query;
      });
    } catch (_) {
      return MockDataSource.fullBodyWorkout;
    }
  }

  @override
  Future<bool> completeWorkout(String workoutId, int calories, int durationSeconds) async {
    return true;
  }
}

class NutritionRepositoryImpl implements NutritionRepository {
  @override
  Future<Map<String, dynamic>> getDailyNutrition() async {
    return {
      'caloriesConsumed': 320,
      'calorieGoal': 2000,
      'carbs': 45,
      'carbsGoal': 250,
      'protein': 18,
      'proteinGoal': 100,
      'fats': 10,
      'fatsGoal': 70,
      'meals': {
        'Breakfast': {'calories': 0, 'goal': 500},
        'Lunch': {'calories': 320, 'goal': 700},
        'Dinner': {'calories': 0, 'goal': 600},
        'Snacks': {'calories': 0, 'goal': 200},
      },
      'recommendedMeals': MockDataSource.recommendedMeals,
    };
  }

  @override
  Future<List<MealEntity>> getMeals({String? category}) async {
    return MockDataSource.recommendedMeals;
  }

  @override
  Future<MealEntity?> getMealDetails(String id) async {
    return MockDataSource.grilledChickenBowl;
  }

  @override
  Future<bool> logMeal(String mealId) async {
    return true;
  }
}

class ActivityRepositoryImpl implements ActivityRepository {
  @override
  Future<Map<String, dynamic>> getActivitySummary(DateTime date) async {
    return {
      'caloriesBurned': 420,
      'activeTime': '1h 20m',
      'steps': 8450,
      'goalsCompleted': '3/4',
      'workoutTime': '1h 20m of 1h 30m',
      'workoutProgress': 0.88,
      'nutritionCalories': '1,650 of 2,000 kcal',
      'nutritionProgress': 0.825,
      'waterIntake': '1.8 L of 2.5 L',
      'waterProgress': 0.72,
      'stepsCount': '8,450 of 10,000',
      'stepsProgress': 0.845,
    };
  }

  @override
  Future<List<ActivityItemEntity>> getDailyActivities(DateTime date) async {
    return MockDataSource.todayActivities;
  }

  @override
  Future<List<Map<String, dynamic>>> getActivityHistory() async {
    return [
      {
        'day': 27,
        'dayName': 'Sat',
        'monthYear': 'Sep 2026',
        'calories': '420 kcal',
        'activeTime': '1h 20m',
        'steps': '8,450',
        'water': '1.8 L',
        'isExpanded': true,
        'activities': MockDataSource.todayActivities,
      },
      {
        'day': 26,
        'dayName': 'Fri',
        'monthYear': 'Sep 2026',
        'calories': '380 kcal',
        'activeTime': '50m',
        'steps': '6,230',
        'water': '1.5 L',
        'isExpanded': false,
        'activities': const [
          ActivityItemEntity(
            id: 'act_fri_1',
            time: '7:00 AM',
            title: 'Upper Body Push',
            subtitle: 'Chest & Shoulders • 50 mins',
            valueText: '380 kcal',
            type: 'workout',
          ),
          ActivityItemEntity(
            id: 'act_fri_2',
            time: '8:30 AM',
            title: 'Protein Oatmeal Bowl',
            subtitle: 'Oats, whey & berries • 400 kcal',
            valueText: '400 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_fri_3',
            time: '11:00 AM',
            title: 'Morning Water',
            subtitle: 'Cold filtered water',
            valueText: '500 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_fri_4',
            time: '1:00 PM',
            title: 'Turkey & Avocado Wrap',
            subtitle: 'Whole grain wrap • 450 kcal',
            valueText: '450 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_fri_5',
            time: '3:30 PM',
            title: 'Hydration Refill',
            subtitle: 'Water bottle refill',
            valueText: '500 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_fri_6',
            time: '5:30 PM',
            title: 'Brisk Walk',
            subtitle: 'Evening park walk • 3,800 steps',
            valueText: '3,800 steps',
            type: 'walking',
          ),
          ActivityItemEntity(
            id: 'act_fri_7',
            time: '7:30 PM',
            title: 'Grilled Steak & Greens',
            subtitle: 'High protein dinner • 520 kcal',
            valueText: '520 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_fri_8',
            time: '9:00 PM',
            title: 'Evening Hydration',
            subtitle: 'Fresh water',
            valueText: '500 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_fri_9',
            time: '10:00 PM',
            title: 'Total Daily Steps',
            subtitle: 'Active steps • 6,230 steps',
            valueText: '6,230 steps',
            type: 'walking',
          ),
        ],
      },
      {
        'day': 25,
        'dayName': 'Thu',
        'monthYear': 'Sep 2026',
        'calories': '520 kcal',
        'activeTime': '1h 40m',
        'steps': '10,210',
        'water': '2.1 L',
        'isExpanded': false,
        'activities': const [
          ActivityItemEntity(
            id: 'act_thu_1',
            time: '6:45 AM',
            title: 'Heavy Leg Day',
            subtitle: 'Squats & Lunges • 60 mins',
            valueText: '520 kcal',
            type: 'workout',
          ),
          ActivityItemEntity(
            id: 'act_thu_2',
            time: '8:15 AM',
            title: 'Scrambled Eggs & Toast',
            subtitle: '3 eggs & whole grain • 380 kcal',
            valueText: '380 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_thu_3',
            time: '10:30 AM',
            title: 'Morning Water',
            subtitle: '1 Liter hydration bottle',
            valueText: '700 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_thu_4',
            time: '12:45 PM',
            title: 'Chicken Brown Rice Bowl',
            subtitle: 'Chicken, rice & veggies • 500 kcal',
            valueText: '500 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_thu_5',
            time: '3:00 PM',
            title: 'Afternoon Step Track',
            subtitle: 'Campus walk • 5,400 steps',
            valueText: '5,400 steps',
            type: 'walking',
          ),
          ActivityItemEntity(
            id: 'act_thu_6',
            time: '5:00 PM',
            title: 'Electrolyte Water',
            subtitle: 'Post-walk hydration',
            valueText: '600 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_thu_7',
            time: '6:30 PM',
            title: 'Core & Abs Finisher',
            subtitle: 'Planks & crunches • 20 mins',
            valueText: '160 kcal',
            type: 'workout',
          ),
          ActivityItemEntity(
            id: 'act_thu_8',
            time: '8:00 PM',
            title: 'Greek Yogurt & Honey',
            subtitle: 'Healthy protein snack • 250 kcal',
            valueText: '250 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_thu_9',
            time: '9:30 PM',
            title: 'Evening Hydration',
            subtitle: 'Pure water',
            valueText: '800 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_thu_10',
            time: '10:30 PM',
            title: 'Step Goal Exceeded',
            subtitle: 'Daily record steps • 10,210 steps',
            valueText: '10,210 steps',
            type: 'walking',
          ),
        ],
      },
      {
        'day': 24,
        'dayName': 'Wed',
        'monthYear': 'Sep 2026',
        'calories': '310 kcal',
        'activeTime': '40m',
        'steps': '5,980',
        'water': '1.2 L',
        'isExpanded': false,
        'activities': const [
          ActivityItemEntity(
            id: 'act_wed_1',
            time: '8:00 AM',
            title: 'Fruit & Nut Smoothie',
            subtitle: 'Banana, spinach & almond milk • 310 kcal',
            valueText: '310 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_wed_2',
            time: '10:00 AM',
            title: 'Morning Water',
            subtitle: 'Fresh water',
            valueText: '400 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_wed_3',
            time: '12:30 PM',
            title: 'Quinoa Veggie Salad',
            subtitle: 'Mediterranean salad • 380 kcal',
            valueText: '380 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_wed_4',
            time: '3:30 PM',
            title: 'Afternoon Water',
            subtitle: 'Bottle refill',
            valueText: '400 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_wed_5',
            time: '5:00 PM',
            title: 'Low Impact Mobility',
            subtitle: 'Spine & hip stretch • 30 mins',
            valueText: '140 kcal',
            type: 'workout',
          ),
          ActivityItemEntity(
            id: 'act_wed_6',
            time: '6:30 PM',
            title: 'Evening Neighborhood Walk',
            subtitle: 'Casual walking • 4,100 steps',
            valueText: '4,100 steps',
            type: 'walking',
          ),
          ActivityItemEntity(
            id: 'act_wed_7',
            time: '7:45 PM',
            title: 'Tofu Stir Fry',
            subtitle: 'Vegetable tofu bowl • 410 kcal',
            valueText: '410 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_wed_8',
            time: '9:30 PM',
            title: 'Hydration',
            subtitle: 'Evening glass',
            valueText: '400 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_wed_9',
            time: '10:00 PM',
            title: 'Daily Steps',
            subtitle: 'Wednesday steps • 5,980 steps',
            valueText: '5,980 steps',
            type: 'walking',
          ),
        ],
      },
      {
        'day': 23,
        'dayName': 'Tue',
        'monthYear': 'Sep 2026',
        'calories': '480 kcal',
        'activeTime': '1h 15m',
        'steps': '9,450',
        'water': '2.0 L',
        'isExpanded': false,
        'activities': const [
          ActivityItemEntity(
            id: 'act_tue_1',
            time: '7:15 AM',
            title: 'Back & Biceps Hypertrophy',
            subtitle: 'Deadlifts & Pull-ups • 55 mins',
            valueText: '450 kcal',
            type: 'workout',
          ),
          ActivityItemEntity(
            id: 'act_tue_2',
            time: '8:45 AM',
            title: 'Whey Protein Shake',
            subtitle: 'Chocolate isolate • 220 kcal',
            valueText: '220 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_tue_3',
            time: '11:00 AM',
            title: 'Morning Water',
            subtitle: 'Hydration',
            valueText: '600 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_tue_4',
            time: '1:00 PM',
            title: 'Tuna & Brown Rice Bowl',
            subtitle: 'Tuna, avocado & rice • 480 kcal',
            valueText: '480 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_tue_5',
            time: '4:30 PM',
            title: 'Power Walk',
            subtitle: 'Brisk interval walk • 5,800 steps',
            valueText: '5,800 steps',
            type: 'walking',
          ),
          ActivityItemEntity(
            id: 'act_tue_6',
            time: '6:00 PM',
            title: 'Pre-Dinner Water',
            subtitle: 'Hydration bottle',
            valueText: '700 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_tue_7',
            time: '7:30 PM',
            title: 'Grilled Chicken & Sweet Potato',
            subtitle: 'Balanced dinner • 510 kcal',
            valueText: '510 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_tue_8',
            time: '9:00 PM',
            title: 'Night Hydration',
            subtitle: 'Water glass',
            valueText: '700 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_tue_9',
            time: '10:00 PM',
            title: 'Total Daily Steps',
            subtitle: 'Target crushed • 9,450 steps',
            valueText: '9,450 steps',
            type: 'walking',
          ),
        ],
      },
      {
        'day': 22,
        'dayName': 'Mon',
        'monthYear': 'Sep 2026',
        'calories': '290 kcal',
        'activeTime': '30m',
        'steps': '4,120',
        'water': '1.0 L',
        'isExpanded': false,
        'activities': const [
          ActivityItemEntity(
            id: 'act_mon_1',
            time: '8:00 AM',
            title: 'Chia Seed Pudding',
            subtitle: 'Chia, oats & milk • 300 kcal',
            valueText: '300 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_mon_2',
            time: '10:30 AM',
            title: 'Morning Water',
            subtitle: 'First bottle',
            valueText: '400 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_mon_3',
            time: '1:00 PM',
            title: 'Lentil Soup & Bread',
            subtitle: 'Hearty warm lunch • 420 kcal',
            valueText: '420 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_mon_4',
            time: '3:30 PM',
            title: 'Afternoon Water',
            subtitle: 'Cold water',
            valueText: '300 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_mon_5',
            time: '5:30 PM',
            title: 'HIIT Conditioning',
            subtitle: 'Jump Rope & Bodyweight • 25 mins',
            valueText: '220 kcal',
            type: 'workout',
          ),
          ActivityItemEntity(
            id: 'act_mon_6',
            time: '6:45 PM',
            title: 'Cool Down Walk',
            subtitle: 'Steps stroll • 2,900 steps',
            valueText: '2,900 steps',
            type: 'walking',
          ),
          ActivityItemEntity(
            id: 'act_mon_7',
            time: '8:00 PM',
            title: 'Grilled Fish & Asparagus',
            subtitle: 'Lean dinner • 390 kcal',
            valueText: '390 kcal',
            type: 'meal',
          ),
          ActivityItemEntity(
            id: 'act_mon_8',
            time: '9:30 PM',
            title: 'Night Water',
            subtitle: 'Bedtime glass',
            valueText: '300 ml',
            type: 'water',
          ),
          ActivityItemEntity(
            id: 'act_mon_9',
            time: '10:00 PM',
            title: 'Monday Total Steps',
            subtitle: 'Day total • 4,120 steps',
            valueText: '4,120 steps',
            type: 'walking',
          ),
        ],
      },
    ];
  }
}

class ShopRepositoryImpl implements ShopRepository {
  @override
  Future<List<ProductEntity>> getProducts({String? category}) async {
    if (category == null || category.isEmpty || category == 'All') {
      return MockDataSource.products;
    }
    return MockDataSource.products
        .where((p) => p.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  @override
  Future<ProductEntity?> getProductById(String id) async {
    try {
      return MockDataSource.products.firstWhere((p) => p.id == id);
    } catch (_) {
      return MockDataSource.products.first;
    }
  }

  @override
  Future<bool> addToCart(String productId, int quantity) async {
    return true;
  }
}
