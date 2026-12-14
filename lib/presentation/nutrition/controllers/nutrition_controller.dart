import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/datasources/local/mock_data_source.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';
import '../../home/controllers/home_controller.dart';

class LoggedFoodItem {
  final String id;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final String time;
  final String mealType; // 'Breakfast', 'Lunch', 'Dinner', 'Snacks'

  const LoggedFoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.time,
    required this.mealType,
  });
}

class FoodNutritionFact {
  final String id;
  final String name;
  final String category;
  final String servingSize;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final double fiber;
  final double sugar;
  final double sodium;
  final double potassium;
  final int calciumPercent;
  final int ironPercent;
  final String highlights;
  final IconData icon;
  final Color tagColor;

  const FoodNutritionFact({
    required this.id,
    required this.name,
    required this.category,
    required this.servingSize,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.fiber = 0.0,
    this.sugar = 0.0,
    this.sodium = 0.0,
    this.potassium = 0.0,
    this.calciumPercent = 0,
    this.ironPercent = 0,
    required this.highlights,
    required this.icon,
    required this.tagColor,
  });
}

class BarcodeProduct {
  final String barcode;
  final String name;
  final String brand;
  final String serving;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final IconData icon;

  const BarcodeProduct({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.serving,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.icon,
  });
}

class NutritionController extends GetxController {
  final GetNutritionDataUseCase getNutritionDataUseCase;
  NutritionController(this.getNutritionDataUseCase);

  final selectedTab = 'Today'.obs;
  final tabs = ['Today', 'Meal Plan', 'Recipes', 'Nutrition Facts'];

  // Global Daily Macro / Calorie Totals
  final caloriesConsumed = 320.obs;
  final calorieGoal = 2000.obs;
  final carbs = 45.obs;
  final carbsGoal = 250.obs;
  final protein = 18.obs;
  final proteinGoal = 100.obs;
  final fats = 10.obs;
  final fatsGoal = 70.obs;

  // Meal Log State
  final selectedDate = 'Today, 5 Oct'.obs;
  final loggedFoods = <LoggedFoodItem>[
    const LoggedFoodItem(
      id: 'log_01',
      name: 'Grilled Chicken Bowl',
      calories: 320,
      protein: 18,
      carbs: 45,
      fats: 10,
      time: '1:15 PM',
      mealType: 'Lunch',
    ),
  ].obs;

  // Meal Targets
  final mealGoals = {
    'Breakfast': 500,
    'Lunch': 700,
    'Dinner': 600,
    'Snacks': 200,
  };

  // Recommended Meals State
  final recommendedMeals = <MealEntity>[].obs;
  final selectedRecipeTag = 'All'.obs;
  final recipeTags = [
    'All',
    'High Protein',
    'Low Carb',
    'Healthy',
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
  ];
  final recipeSearchQuery = ''.obs;
  final favoriteMealIds = <String>{'meal_gcb_01'}.obs;

  @override
  void onInit() {
    super.onInit();
    loadNutritionData();
  }

  void loadNutritionData() async {
    try {
      final meals = await getNutritionDataUseCase.getMeals();
      if (meals.isNotEmpty) {
        recommendedMeals.value = meals;
      } else {
        recommendedMeals.value = MockDataSource.recommendedMeals;
      }
    } catch (_) {
      recommendedMeals.value = MockDataSource.recommendedMeals;
    }
  }

  void selectTab(String tab) {
    selectedTab.value = tab;
  }

  // ── Meal Logging Actions ──
  int caloriesForMealType(String mealType) {
    return loggedFoods
        .where((item) => item.mealType.toLowerCase() == mealType.toLowerCase())
        .fold(0, (sum, item) => sum + item.calories);
  }

  List<LoggedFoodItem> foodsForMealType(String mealType) {
    return loggedFoods
        .where((item) => item.mealType.toLowerCase() == mealType.toLowerCase())
        .toList();
  }

  void logFood({
    required String mealType,
    required String name,
    required int calories,
    int protein = 10,
    int carbs = 20,
    int fats = 5,
  }) {
    final newItem = LoggedFoodItem(
      id: 'log_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fats: fats,
      time: TimeOfDay.now().format(Get.context!),
      mealType: mealType,
    );

    loggedFoods.add(newItem);
    caloriesConsumed.value += calories;
    this.protein.value += protein;
    this.carbs.value += carbs;
    this.fats.value += fats;

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().calories.value += calories;
    }

    Get.snackbar(
      'Meal Logged',
      'Added $name ($calories kcal) to $mealType',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  void removeFood(LoggedFoodItem item) {
    loggedFoods.remove(item);
    caloriesConsumed.value = (caloriesConsumed.value - item.calories).clamp(0, 99999);
    protein.value = (protein.value - item.protein).clamp(0, 99999);
    carbs.value = (carbs.value - item.carbs).clamp(0, 99999);
    fats.value = (fats.value - item.fats).clamp(0, 99999);

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().calories.value =
          (Get.find<HomeController>().calories.value - item.calories).clamp(0, 99999);
    }
  }

  // ── Recipe / Recommended Actions ──
  List<MealEntity> get filteredRecommendedMeals {
    return recommendedMeals.where((meal) {
      final matchesSearch = recipeSearchQuery.value.isEmpty ||
          meal.title.toLowerCase().contains(recipeSearchQuery.value.toLowerCase()) ||
          meal.description.toLowerCase().contains(recipeSearchQuery.value.toLowerCase());

      if (!matchesSearch) return false;

      final tag = selectedRecipeTag.value;
      if (tag == 'All') return true;
      if (meal.category.toLowerCase() == tag.toLowerCase()) return true;
      if (meal.tags.any((t) => t.toLowerCase() == tag.toLowerCase())) return true;

      return false;
    }).toList();
  }

  // ── Nutrition Insights State ──
  final selectedInsightTimeframe = 'Today'.obs;
  final insightTimeframes = ['Today', 'This Week', 'This Month'];

  final weeklyCalorieData = <Map<String, dynamic>>[
    {'day': 'Mon', 'cals': 1850},
    {'day': 'Tue', 'cals': 1920},
    {'day': 'Wed', 'cals': 2080},
    {'day': 'Thu', 'cals': 1790},
    {'day': 'Fri', 'cals': 2020},
    {'day': 'Sat', 'cals': 1950},
    {'day': 'Sun', 'cals': 320},
  ].obs;

  int get goalRemainingPercent {
    final g = calorieGoal.value;
    final c = caloriesConsumed.value;
    if (g <= 0) return 0;
    return (((g - c) / g) * 100).clamp(0, 100).round();
  }

  // ── Timeframe-based Reactive Getters ──
  String get timeframeBudgetTitle {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return 'Weekly Calorie Budget';
      case 'This Month':
        return 'Monthly Calorie Budget';
      case 'Today':
      default:
        return 'Daily Calorie Budget';
    }
  }

  String get timeframeGoalLabel {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return 'Weekly Goal';
      case 'This Month':
        return 'Monthly Goal';
      case 'Today':
      default:
        return 'Daily Goal';
    }
  }

  int get timeframeCalorieGoal {
    final daily = calorieGoal.value;
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return daily * 7;
      case 'This Month':
        return daily * 30;
      case 'Today':
      default:
        return daily;
    }
  }

  int get timeframeCaloriesConsumed {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return 1850 + 1920 + 2080 + 1790 + 2020 + 1950 + caloriesConsumed.value;
      case 'This Month':
        return 36500 + 1850 + 1920 + 2080 + 1790 + 2020 + 1950 + caloriesConsumed.value;
      case 'Today':
      default:
        return caloriesConsumed.value;
    }
  }

  int get timeframeCaloriesRemaining {
    final g = timeframeCalorieGoal;
    final c = timeframeCaloriesConsumed;
    return (g - c).clamp(0, 999999);
  }

  double get timeframeCalorieProgress {
    final g = timeframeCalorieGoal;
    if (g <= 0) return 0.0;
    return (timeframeCaloriesConsumed / g).clamp(0.0, 1.0);
  }

  int get timeframeRemainingPercent {
    final g = timeframeCalorieGoal;
    if (g <= 0) return 0;
    final r = timeframeCaloriesRemaining;
    return ((r / g) * 100).clamp(0, 100).round();
  }

  // Timeframe Macros
  int get timeframeCarbsConsumed {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return 1420 + carbs.value;
      case 'This Month':
        return 5850 + carbs.value;
      case 'Today':
      default:
        return carbs.value;
    }
  }

  int get timeframeCarbsGoal {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return carbsGoal.value * 7;
      case 'This Month':
        return carbsGoal.value * 30;
      case 'Today':
      default:
        return carbsGoal.value;
    }
  }

  int get timeframeProteinConsumed {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return 615 + protein.value;
      case 'This Month':
        return 2580 + protein.value;
      case 'Today':
      default:
        return protein.value;
    }
  }

  int get timeframeProteinGoal {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return proteinGoal.value * 7;
      case 'This Month':
        return proteinGoal.value * 30;
      case 'Today':
      default:
        return proteinGoal.value;
    }
  }

  int get timeframeFatsConsumed {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return 395 + fats.value;
      case 'This Month':
        return 1640 + fats.value;
      case 'Today':
      default:
        return fats.value;
    }
  }

  int get timeframeFatsGoal {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return fatsGoal.value * 7;
      case 'This Month':
        return fatsGoal.value * 30;
      case 'Today':
      default:
        return fatsGoal.value;
    }
  }

  // Timeframe Meal Breakdown
  Map<String, int> get timeframeMealBreakdown {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return {
          'Breakfast': 2950,
          'Lunch': 4450,
          'Dinner': 3450,
          'Snacks': 1080,
        };
      case 'This Month':
        return {
          'Breakfast': 12200,
          'Lunch': 18400,
          'Dinner': 13800,
          'Snacks': 3800,
        };
      case 'Today':
      default:
        return {
          'Breakfast': caloriesForMealType('Breakfast'),
          'Lunch': caloriesForMealType('Lunch'),
          'Dinner': caloriesForMealType('Dinner'),
          'Snacks': caloriesForMealType('Snacks'),
        };
    }
  }

  // Timeframe Chart Data
  String get timeframeChartTitle {
    switch (selectedInsightTimeframe.value) {
      case 'Today':
        return "Today's Intake Schedule";
      case 'This Month':
        return 'Monthly Calorie Trend';
      case 'This Week':
      default:
        return 'Weekly Calorie Intake';
    }
  }

  String get timeframeChartSubtitle {
    switch (selectedInsightTimeframe.value) {
      case 'Today':
        return '${caloriesConsumed.value} kcal consumed';
      case 'This Month':
        return 'Avg ${(timeframeCaloriesConsumed / 30).round()} kcal/day';
      case 'This Week':
      default:
        return 'Avg ${(timeframeCaloriesConsumed / 7).round()} kcal/day';
    }
  }

  List<Map<String, dynamic>> get timeframeChartBars {
    switch (selectedInsightTimeframe.value) {
      case 'Today':
        final bk = caloriesForMealType('Breakfast');
        return [
          {'label': '8 AM', 'cals': bk > 0 ? bk : 320, 'isHighlight': true},
          {'label': '12 PM', 'cals': caloriesForMealType('Lunch'), 'isHighlight': false},
          {'label': '4 PM', 'cals': caloriesForMealType('Snacks'), 'isHighlight': false},
          {'label': '8 PM', 'cals': caloriesForMealType('Dinner'), 'isHighlight': false},
        ];
      case 'This Month':
        return [
          {'label': 'W1', 'cals': 13850, 'isHighlight': false},
          {'label': 'W2', 'cals': 13420, 'isHighlight': false},
          {'label': 'W3', 'cals': 14100, 'isHighlight': false},
          {'label': 'W4', 'cals': 11930, 'isHighlight': true},
        ];
      case 'This Week':
      default:
        return [
          {'label': 'Mon', 'cals': 1850, 'isHighlight': false},
          {'label': 'Tue', 'cals': 1920, 'isHighlight': false},
          {'label': 'Wed', 'cals': 2080, 'isHighlight': false},
          {'label': 'Thu', 'cals': 1790, 'isHighlight': false},
          {'label': 'Fri', 'cals': 2020, 'isHighlight': false},
          {'label': 'Sat', 'cals': 1950, 'isHighlight': false},
          {'label': 'Sun', 'cals': caloriesConsumed.value, 'isHighlight': true},
        ];
    }
  }

  List<String> get timeframeCoachTips {
    switch (selectedInsightTimeframe.value) {
      case 'This Week':
        return [
          '• Great consistency! You stayed within 5% of your daily budget on 5 out of 7 days this week.',
          '• Weekly protein reached 88% of your ${timeframeProteinGoal}g target. Healthy protein snacks will help bridge the gap.',
        ];
      case 'This Month':
        return [
          '• Monthly trend: Your daily average intake is ${(timeframeCaloriesConsumed / 30).round()} kcal/day, achieving a steady and healthy deficit.',
          '• Nutrient diversity improved by 14% this month with sustained whole-food choices. Keep it up!',
        ];
      case 'Today':
      default:
        return [
          '• You have $timeframeCaloriesRemaining kcal remaining today. Make sure to hit your ${proteinGoal.value}g protein target with dinner.',
          '• Hydration Alert: Drink at least 2.5L of water today to maximize workout recovery.',
        ];
    }
  }

  void updateCalorieGoal(int newGoal) {
    if (newGoal > 0) {
      calorieGoal.value = newGoal;
      carbsGoal.value = (newGoal * 0.50 / 4).round();
      proteinGoal.value = (newGoal * 0.25 / 4).round();
      fatsGoal.value = (newGoal * 0.25 / 9).round();
      Get.snackbar(
        'Goal Updated',
        'Daily calorie goal set to $newGoal kcal',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryMint,
        colorText: AppColors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void toggleFavoriteMeal(String mealId) {
    if (favoriteMealIds.contains(mealId)) {
      favoriteMealIds.remove(mealId);
    } else {
      favoriteMealIds.add(mealId);
    }
  }

  void openMealDetails(MealEntity meal) {
    Get.toNamed(AppRoutes.mealDetails, arguments: meal);
  }

  // ── Nutrition Facts State & Database ──
  final nutritionFactsSearchQuery = ''.obs;
  final selectedNutritionFactCategory = 'All'.obs;
  final nutritionFactCategories = [
    'All',
    'Protein',
    'Carbs',
    'Healthy Fats',
    'Fiber Rich',
    'Dairy & Eggs',
    'Vegetables',
  ];

  final nutritionFactItems = <FoodNutritionFact>[
    const FoodNutritionFact(
      id: 'nf_01',
      name: 'Grilled Chicken Breast',
      category: 'Protein',
      servingSize: '100g cooked',
      calories: 165,
      protein: 31.0,
      carbs: 0.0,
      fats: 3.6,
      fiber: 0.0,
      sugar: 0.0,
      sodium: 74.0,
      potassium: 256.0,
      ironPercent: 6,
      calciumPercent: 1,
      highlights: 'Lean complete protein benchmark, zero carbohydrates, rich in niacin and phosphorus.',
      icon: Icons.egg_outlined,
      tagColor: Color(0xFFE879A8),
    ),
    const FoodNutritionFact(
      id: 'nf_02',
      name: 'Wild Atlantic Salmon',
      category: 'Healthy Fats',
      servingSize: '100g fillet',
      calories: 208,
      protein: 22.0,
      carbs: 0.0,
      fats: 13.0,
      fiber: 0.0,
      sugar: 0.0,
      sodium: 59.0,
      potassium: 363.0,
      ironPercent: 5,
      calciumPercent: 2,
      highlights: 'Abundant in EPA & DHA Omega-3 fatty acids for cardiovascular and brain health.',
      icon: Icons.set_meal_rounded,
      tagColor: AppColors.peach,
    ),
    const FoodNutritionFact(
      id: 'nf_03',
      name: 'Whole Rolled Oats',
      category: 'Fiber Rich',
      servingSize: '100g dry',
      calories: 389,
      protein: 16.9,
      carbs: 66.3,
      fats: 6.9,
      fiber: 10.6,
      sugar: 0.8,
      sodium: 2.0,
      potassium: 429.0,
      ironPercent: 26,
      calciumPercent: 5,
      highlights: 'High in Beta-Glucan soluble fiber to sustain energy, promote satiety and heart health.',
      icon: Icons.grain_rounded,
      tagColor: AppColors.yellowAccent,
    ),
    const FoodNutritionFact(
      id: 'nf_04',
      name: 'Hass Avocado',
      category: 'Healthy Fats',
      servingSize: '100g fresh',
      calories: 160,
      protein: 2.0,
      carbs: 8.5,
      fats: 14.7,
      fiber: 6.7,
      sugar: 0.7,
      sodium: 7.0,
      potassium: 485.0,
      ironPercent: 3,
      calciumPercent: 1,
      highlights: 'Heart-healthy monounsaturated oleic acid and higher potassium content than bananas.',
      icon: Icons.spa_rounded,
      tagColor: AppColors.primaryMintDark,
    ),
    const FoodNutritionFact(
      id: 'nf_05',
      name: 'Greek Yogurt (0% Plain)',
      category: 'Dairy & Eggs',
      servingSize: '100g cup',
      calories: 59,
      protein: 10.3,
      carbs: 3.6,
      fats: 0.4,
      fiber: 0.0,
      sugar: 3.2,
      sodium: 36.0,
      potassium: 141.0,
      ironPercent: 1,
      calciumPercent: 11,
      highlights: 'Strained dairy providing double the protein of traditional yogurt with gut-friendly probiotics.',
      icon: Icons.local_cafe_rounded,
      tagColor: AppColors.blueAccent,
    ),
    const FoodNutritionFact(
      id: 'nf_06',
      name: 'Organic Whole Eggs',
      category: 'Dairy & Eggs',
      servingSize: '100g (2 large eggs)',
      calories: 155,
      protein: 13.0,
      carbs: 1.1,
      fats: 11.0,
      fiber: 0.0,
      sugar: 1.1,
      sodium: 124.0,
      potassium: 126.0,
      ironPercent: 9,
      calciumPercent: 5,
      highlights: 'Complete bio-available amino acid profile, choline for cognitive function and lutein for vision.',
      icon: Icons.breakfast_dining_rounded,
      tagColor: AppColors.peach,
    ),
    const FoodNutritionFact(
      id: 'nf_07',
      name: 'Fresh Baby Spinach',
      category: 'Vegetables',
      servingSize: '100g raw',
      calories: 23,
      protein: 2.9,
      carbs: 3.6,
      fats: 0.4,
      fiber: 2.2,
      sugar: 0.4,
      sodium: 79.0,
      potassium: 558.0,
      ironPercent: 15,
      calciumPercent: 10,
      highlights: 'Superfood leafy green loaded with Vitamin K, folate, iron, and cellular antioxidants.',
      icon: Icons.eco_rounded,
      tagColor: AppColors.primaryMint,
    ),
    const FoodNutritionFact(
      id: 'nf_08',
      name: 'Baked Sweet Potato',
      category: 'Carbs',
      servingSize: '100g baked',
      calories: 90,
      protein: 2.0,
      carbs: 20.7,
      fats: 0.15,
      fiber: 3.3,
      sugar: 6.5,
      sodium: 36.0,
      potassium: 475.0,
      ironPercent: 4,
      calciumPercent: 4,
      highlights: 'Slow-digesting complex carbohydrate packed with Vitamin A Beta-Carotene.',
      icon: Icons.dinner_dining_rounded,
      tagColor: AppColors.coral,
    ),
    const FoodNutritionFact(
      id: 'nf_09',
      name: 'Raw California Almonds',
      category: 'Healthy Fats',
      servingSize: '100g raw',
      calories: 579,
      protein: 21.2,
      carbs: 21.6,
      fats: 49.9,
      fiber: 12.5,
      sugar: 4.4,
      sodium: 1.0,
      potassium: 733.0,
      ironPercent: 21,
      calciumPercent: 26,
      highlights: 'Exceptional source of Vitamin E, plant magnesium and prebiotic fiber for workout recovery.',
      icon: Icons.grass_rounded,
      tagColor: AppColors.yellowAccent,
    ),
    const FoodNutritionFact(
      id: 'nf_10',
      name: 'Cooked Quinoa',
      category: 'Carbs',
      servingSize: '100g cooked',
      calories: 120,
      protein: 4.4,
      carbs: 21.3,
      fats: 1.9,
      fiber: 2.8,
      sugar: 0.9,
      sodium: 7.0,
      potassium: 172.0,
      ironPercent: 8,
      calciumPercent: 2,
      highlights: 'Naturally gluten-free grain containing all 9 essential amino acids with low glycemic response.',
      icon: Icons.rice_bowl_rounded,
      tagColor: AppColors.lavender,
    ),
  ];

  List<FoodNutritionFact> get filteredNutritionFacts {
    final query = nutritionFactsSearchQuery.value.trim().toLowerCase();
    final cat = selectedNutritionFactCategory.value;

    return nutritionFactItems.where((item) {
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.highlights.toLowerCase().contains(query);

      if (!matchesQuery) return false;

      if (cat == 'All') return true;
      return item.category.toLowerCase() == cat.toLowerCase();
    }).toList();
  }

  // ── Barcode Scanner Demo Products ──
  final barcodeProducts = <BarcodeProduct>[
    const BarcodeProduct(
      barcode: '89010023451',
      name: 'Quest Chocolate Peanut Butter Bar',
      brand: 'Quest Nutrition',
      serving: '1 bar (60g)',
      calories: 210,
      protein: 20,
      carbs: 22,
      fats: 7,
      icon: Icons.fitness_center_rounded,
    ),
    const BarcodeProduct(
      barcode: '89020034562',
      name: 'Chobani 0% Plain Greek Yogurt',
      brand: 'Chobani',
      serving: '1 cup (170g)',
      calories: 120,
      protein: 16,
      carbs: 9,
      fats: 0,
      icon: Icons.local_cafe_rounded,
    ),
    const BarcodeProduct(
      barcode: '89030045673',
      name: 'Quaker Instant Whole Rolled Oats',
      brand: 'Quaker',
      serving: '1 packet (40g)',
      calories: 150,
      protein: 5,
      carbs: 27,
      fats: 3,
      icon: Icons.grain_rounded,
    ),
    const BarcodeProduct(
      barcode: '89040056784',
      name: 'Fairlife Core Power High Protein Shake',
      brand: 'Fairlife',
      serving: '1 bottle (414ml)',
      calories: 230,
      protein: 42,
      carbs: 8,
      fats: 4,
      icon: Icons.local_drink_rounded,
    ),
  ];

  BarcodeProduct? findBarcodeProduct(String code) {
    final clean = code.trim().toLowerCase();
    for (var prod in barcodeProducts) {
      if (prod.barcode == clean || prod.name.toLowerCase().contains(clean) || prod.brand.toLowerCase().contains(clean)) {
        return prod;
      }
    }
    return null;
  }
}
