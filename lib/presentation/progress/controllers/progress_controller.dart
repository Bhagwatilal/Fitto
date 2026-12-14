import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/usecases/fitto_usecases.dart';

class ProgressController extends GetxController {
  final GetDashboardDataUseCase getDashboardDataUseCase;
  ProgressController(this.getDashboardDataUseCase);

  // Selected tab & timeframe
  final selectedTab = 'Overview'.obs;
  final selectedTimeframe = 'This Week'.obs;

  final tabs = ['Overview', 'Workouts', 'Nutrition', 'Activity'];
  final timeframes = ['Today', 'This Week', 'This Month', 'This Year'];

  // Legacy observables for backward compatibility
  final weeklyProgress = 0.60.obs;
  final steps = 7532.obs;
  final calories = 320.obs;
  final activeMinutes = 45.obs;
  final workoutsCount = 3.obs;

  // Dynamic reactive metrics based on selected timeframe
  final progressSubtitle = "Keep going! You're 60% towards your weekly goal.".obs;
  final progressFraction = 0.60.obs;
  final progressPercentageText = '60%'.obs;

  // Overview 4 stats
  final stepsDisplay = '7,532'.obs;
  final stepsTargetDisplay = '/ 10,000'.obs;
  final stepsFraction = 0.75.obs;

  final caloriesDisplay = '320'.obs;
  final caloriesTargetDisplay = '/ 500 kcal'.obs;
  final caloriesFraction = 0.64.obs;

  final activeTimeDisplay = '45'.obs;
  final activeTimeTargetDisplay = '/ 60 mins'.obs;
  final activeTimeFraction = 0.75.obs;

  final workoutsDisplay = '3'.obs;
  final workoutsTargetDisplay = '/ 5 sessions'.obs;
  final workoutsFraction = 0.60.obs;

  // Workouts tab metrics
  final workoutSessionsDone = '4'.obs;
  final workoutSessionsTarget = '/ 5 sessions'.obs;
  final workoutMinutesTotal = '185 mins'.obs;
  final workoutCaloriesBurned = '1,420 kcal'.obs;
  final workoutConsistencyFraction = 0.80.obs;

  // Nutrition tab metrics
  final nutritionCaloriesAvg = '1,940'.obs;
  final nutritionCaloriesTarget = '/ 2,100 kcal'.obs;
  final proteinGrams = 145.obs;
  final proteinTarget = 150;
  final carbsGrams = 195.obs;
  final carbsTarget = 220;
  final fatGrams = 52.obs;
  final fatTarget = 65;
  final waterIntakeMl = 2400.obs;
  final waterTargetMl = 3000;

  // Activity tab metrics
  final distanceKm = '6.8'.obs;
  final distanceTarget = '/ 8.0 km'.obs;
  final activeBurnKcal = '480'.obs;
  final activeBurnTarget = '/ 600 kcal'.obs;
  final avgHeartRate = '72'.obs;
  final floorsClimbed = '14'.obs;
  final moveRingFraction = 0.85.obs;
  final exerciseRingFraction = 0.75.obs;
  final standRingFraction = 0.92.obs;

  void selectTab(String tab) {
    selectedTab.value = tab;
    // Kept on this screen as requested - no redirect!
  }

  void selectTimeframe(String timeframe) {
    selectedTimeframe.value = timeframe;
    _updateDataForTimeframe(timeframe);
  }

  void addWater(int ml) {
    waterIntakeMl.value = (waterIntakeMl.value + ml).clamp(0, 5000);
    Get.snackbar(
      'Hydration Updated',
      'Added ${ml}ml of water! Total: ${waterIntakeMl.value}ml / ${waterTargetMl}ml',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1E242B),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  void resetWater() {
    waterIntakeMl.value = 0;
  }

  void _updateDataForTimeframe(String timeframe) {
    switch (timeframe) {
      case 'Today':
        progressSubtitle.value = "Great work! You're 75% towards today's daily goals.";
        progressFraction.value = 0.75;
        progressPercentageText.value = '75%';
        weeklyProgress.value = 0.75;

        stepsDisplay.value = '7,532';
        stepsTargetDisplay.value = '/ 10,000';
        stepsFraction.value = 0.75;
        steps.value = 7532;

        caloriesDisplay.value = '320';
        caloriesTargetDisplay.value = '/ 500 kcal';
        caloriesFraction.value = 0.64;
        calories.value = 320;

        activeTimeDisplay.value = '45';
        activeTimeTargetDisplay.value = '/ 60 mins';
        activeTimeFraction.value = 0.75;
        activeMinutes.value = 45;

        workoutsDisplay.value = '1';
        workoutsTargetDisplay.value = '/ 1 session';
        workoutsFraction.value = 1.0;
        workoutsCount.value = 1;

        workoutSessionsDone.value = '1';
        workoutSessionsTarget.value = '/ 1 session';
        workoutMinutesTotal.value = '45 mins';
        workoutCaloriesBurned.value = '320 kcal';
        workoutConsistencyFraction.value = 1.0;

        distanceKm.value = '5.4';
        distanceTarget.value = '/ 7.0 km';
        activeBurnKcal.value = '320';
        activeBurnTarget.value = '/ 500 kcal';
        floorsClimbed.value = '8';
        break;

      case 'This Week':
        progressSubtitle.value = "Keep going! You're 60% towards your weekly goal.";
        progressFraction.value = 0.60;
        progressPercentageText.value = '60%';
        weeklyProgress.value = 0.60;

        stepsDisplay.value = '52,430';
        stepsTargetDisplay.value = '/ 70,000';
        stepsFraction.value = 0.75;
        steps.value = 52430;

        caloriesDisplay.value = '2,450';
        caloriesTargetDisplay.value = '/ 3,500 kcal';
        caloriesFraction.value = 0.70;
        calories.value = 2450;

        activeTimeDisplay.value = '315';
        activeTimeTargetDisplay.value = '/ 420 mins';
        activeTimeFraction.value = 0.75;
        activeMinutes.value = 315;

        workoutsDisplay.value = '3';
        workoutsTargetDisplay.value = '/ 5 sessions';
        workoutsFraction.value = 0.60;
        workoutsCount.value = 3;

        workoutSessionsDone.value = '4';
        workoutSessionsTarget.value = '/ 5 sessions';
        workoutMinutesTotal.value = '185 mins';
        workoutCaloriesBurned.value = '1,420 kcal';
        workoutConsistencyFraction.value = 0.80;

        distanceKm.value = '37.8';
        distanceTarget.value = '/ 50.0 km';
        activeBurnKcal.value = '2,450';
        activeBurnTarget.value = '/ 3,500 kcal';
        floorsClimbed.value = '64';
        break;

      case 'This Month':
        progressSubtitle.value = "Outstanding dedication! You're at 78% for this month.";
        progressFraction.value = 0.78;
        progressPercentageText.value = '78%';
        weeklyProgress.value = 0.78;

        stepsDisplay.value = '218,400';
        stepsTargetDisplay.value = '/ 280,000';
        stepsFraction.value = 0.78;
        steps.value = 218400;

        caloriesDisplay.value = '10,800';
        caloriesTargetDisplay.value = '/ 14,000 kcal';
        caloriesFraction.value = 0.77;
        calories.value = 10800;

        activeTimeDisplay.value = '1,350';
        activeTimeTargetDisplay.value = '/ 1,800 mins';
        activeTimeFraction.value = 0.75;
        activeMinutes.value = 1350;

        workoutsDisplay.value = '14';
        workoutsTargetDisplay.value = '/ 20 sessions';
        workoutsFraction.value = 0.70;
        workoutsCount.value = 14;

        workoutSessionsDone.value = '14';
        workoutSessionsTarget.value = '/ 20 sessions';
        workoutMinutesTotal.value = '820 mins';
        workoutCaloriesBurned.value = '6,250 kcal';
        workoutConsistencyFraction.value = 0.70;

        distanceKm.value = '154.2';
        distanceTarget.value = '/ 200.0 km';
        activeBurnKcal.value = '10,800';
        activeBurnTarget.value = '/ 14,000 kcal';
        floorsClimbed.value = '280';
        break;

      case 'This Year':
        progressSubtitle.value = "Phenomenal consistency! 84% yearly targets achieved.";
        progressFraction.value = 0.84;
        progressPercentageText.value = '84%';
        weeklyProgress.value = 0.84;

        stepsDisplay.value = '2.45M';
        stepsTargetDisplay.value = '/ 3.0M';
        stepsFraction.value = 0.82;
        steps.value = 2450000;

        caloriesDisplay.value = '118.5K';
        caloriesTargetDisplay.value = '/ 150K kcal';
        caloriesFraction.value = 0.79;
        calories.value = 118500;

        activeTimeDisplay.value = '14,200';
        activeTimeTargetDisplay.value = '/ 18,000 mins';
        activeTimeFraction.value = 0.79;
        activeMinutes.value = 14200;

        workoutsDisplay.value = '156';
        workoutsTargetDisplay.value = '/ 200 sessions';
        workoutsFraction.value = 0.78;
        workoutsCount.value = 156;

        workoutSessionsDone.value = '156';
        workoutSessionsTarget.value = '/ 200 sessions';
        workoutMinutesTotal.value = '9,450 mins';
        workoutCaloriesBurned.value = '74,200 kcal';
        workoutConsistencyFraction.value = 0.78;

        distanceKm.value = '1,840';
        distanceTarget.value = '/ 2,200 km';
        activeBurnKcal.value = '118.5K';
        activeBurnTarget.value = '/ 150K kcal';
        floorsClimbed.value = '3,240';
        break;
    }
  }

  void onProgressHeroTap() {
    Get.toNamed(AppRoutes.activityHistory);
  }

  void onWorkoutSummaryTap() {
    Get.toNamed(AppRoutes.workoutDetails);
  }
}
