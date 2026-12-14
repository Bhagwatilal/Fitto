import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../data/datasources/local/mock_data_source.dart';
import '../../nutrition/controllers/nutrition_controller.dart';
import '../../home/controllers/home_controller.dart';

class MealDetailsController extends GetxController {
  final meal = Rx<MealEntity>(MockDataSource.grilledChickenBowl);
  final isFavorite = false.obs;
  final servings = 1.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is MealEntity) {
      meal.value = Get.arguments as MealEntity;
    }
  }

  void toggleFavorite() {
    isFavorite.value = !isFavorite.value;
  }

  void incrementServings() {
    if (servings.value < 10) servings.value++;
  }

  void decrementServings() {
    if (servings.value > 1) servings.value--;
  }

  void cycleServings() {
    if (servings.value >= 4) {
      servings.value = 1;
    } else {
      servings.value++;
    }
  }

  void addToMealLog() {
    final count = servings.value;
    final addedCalories = meal.value.calories * count;
    final addedCarbs = meal.value.carbs * count;
    final addedProtein = meal.value.protein * count;
    final addedFats = meal.value.fats * count;

    if (Get.isRegistered<NutritionController>()) {
      final nutritionCtrl = Get.find<NutritionController>();
      nutritionCtrl.caloriesConsumed.value += addedCalories;
      nutritionCtrl.carbs.value += addedCarbs;
      nutritionCtrl.protein.value += addedProtein;
      nutritionCtrl.fats.value += addedFats;
    }

    if (Get.isRegistered<HomeController>()) {
      final homeCtrl = Get.find<HomeController>();
      homeCtrl.calories.value += addedCalories;
    }

    Get.snackbar(
      'Meal Logged!',
      '+$addedCalories kcal & macros added to daily plan ($count serving${count > 1 ? 's' : ''})',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}
