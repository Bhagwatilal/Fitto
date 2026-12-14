import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';

class SettingsController extends GetxController {
  // Goals & Preferences
  final fitnessGoal = 'Build Muscle'.obs;
  final targetDays = 4.obs;
  final dailyCalories = 2100.obs;
  final targetWeight = 70.0.obs;

  // Nutrition Preferences
  final dietType = 'High Protein'.obs;
  final mealsPerDay = 4.obs;
  final waterTargetLiters = 3.0.obs;
  final allergies = <String>['Gluten-Free'].obs;

  // Workout Preferences
  final workoutType = 'Strength & Hypertrophy'.obs;
  final experienceLevel = 'Intermediate'.obs;
  final workoutDuration = 45.obs; // mins
  final restTime = 60.obs; // secs
  final equipment = 'Full Gym'.obs;

  // Notifications
  final notificationsEnabled = true.obs;
  final marketingUpdatesEnabled = false.obs;

  // App Settings
  final appearance = 'System'.obs;
  final language = 'English'.obs;
  final units = 'Metric (kg, cm)'.obs;

  void toggleNotifications(bool val) {
    notificationsEnabled.value = val;
    Get.snackbar(
      val ? 'Notifications Enabled' : 'Notifications Disabled',
      val
          ? 'You will receive workout reminders and meal alerts.'
          : 'Workout and meal reminders have been muted.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: val ? AppColors.primaryMint : AppColors.cardDark,
      colorText: val ? AppColors.black : AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void toggleMarketing(bool val) {
    marketingUpdatesEnabled.value = val;
    Get.snackbar(
      val ? 'Marketing Updates Enabled' : 'Marketing Updates Disabled',
      val
          ? 'You will receive exclusive offers, new product alerts, and tips.'
          : 'Promotional updates and marketing tips have been turned off.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: val ? AppColors.primaryMint : AppColors.cardDark,
      colorText: val ? AppColors.black : AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void updateFitnessGoals({
    required String goal,
    required int days,
    required int calories,
    required double weight,
  }) {
    fitnessGoal.value = goal;
    targetDays.value = days;
    dailyCalories.value = calories;
    targetWeight.value = weight;

    Get.snackbar(
      'Fitness Goals Updated',
      'Goal set to $goal ($days days/week, $calories kcal/day)',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.black,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void updateNutritionPreferences({
    required String diet,
    required int meals,
    required double water,
    required List<String> selectedAllergies,
  }) {
    dietType.value = diet;
    mealsPerDay.value = meals;
    waterTargetLiters.value = water;
    allergies.assignAll(selectedAllergies);

    Get.snackbar(
      'Nutrition Preferences Saved',
      'Diet: $diet • $meals meals/day • ${water}L water',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.black,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void updateWorkoutPreferences({
    required String type,
    required String level,
    required int duration,
    required int rest,
    required String equip,
  }) {
    workoutType.value = type;
    experienceLevel.value = level;
    workoutDuration.value = duration;
    restTime.value = rest;
    equipment.value = equip;

    Get.snackbar(
      'Workout Preferences Saved',
      '$type • $duration mins • $equip',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.black,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void setAppearance(String mode) {
    appearance.value = mode;
    if (mode == 'Light') {
      Get.changeThemeMode(ThemeMode.light);
    } else if (mode == 'Dark') {
      Get.changeThemeMode(ThemeMode.dark);
    } else {
      Get.changeThemeMode(ThemeMode.system);
    }

    Get.snackbar(
      'Theme Updated',
      'App appearance set to $mode.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.black,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void setLanguage(String lang) {
    language.value = lang;
    Get.snackbar(
      'Language Changed',
      'Preferred language set to $lang.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.black,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void setUnits(String selectedUnits) {
    units.value = selectedUnits;
    Get.snackbar(
      'Units Updated',
      'Measurement system set to $selectedUnits.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryMint,
      colorText: AppColors.black,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void logout() {
    Get.offAllNamed(AppRoutes.login);
  }
}
