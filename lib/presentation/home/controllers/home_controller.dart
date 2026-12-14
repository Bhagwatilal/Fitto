import 'package:get/get.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';

class HomeController extends GetxController {
  final GetDashboardDataUseCase getDashboardDataUseCase;
  HomeController(this.getDashboardDataUseCase);

  final isLoading = false.obs;
  final userName = 'Bhagwatilal'.obs;
  final userGender = 'Male'.obs;
  final todayGoalPercentage = 0.60.obs;
  final steps = 7532.obs;
  final calories = 320.obs;
  final activeMinutes = 45.obs;
  final recommendedWorkouts = <WorkoutEntity>[].obs;

  String get genderLottieAsset {
    final g = userGender.value.toLowerCase().trim();
    if (g == 'female' || g == 'women' || g == 'woman') {
      return AppAssets.lottieWomen;
    } else if (g == 'male' || g == 'men' || g == 'man') {
      return AppAssets.lottieMen;
    } else {
      return AppAssets.lottieOther;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  void loadDashboardData() async {
    isLoading.value = true;
    try {
      final data = await getDashboardDataUseCase.execute();
      final user = data['user'] as UserEntity?;
      if (user != null) {
        userName.value = user.name;
        userGender.value = user.gender;
      }
      todayGoalPercentage.value = (data['todayGoalPercentage'] as double?) ?? 0.60;
      steps.value = (data['steps'] as int?) ?? 7532;
      calories.value = (data['calories'] as int?) ?? 320;
      activeMinutes.value = (data['activeMinutes'] as int?) ?? 45;
      recommendedWorkouts.value = (data['recommendedWorkouts'] as List<WorkoutEntity>?) ?? [];
    } catch (_) {
      // Fallback handled by reactive defaults
    } finally {
      isLoading.value = false;
    }
  }

  void onStartWorkout() {
    Get.toNamed(AppRoutes.workoutDetails);
  }

  void onWorkoutSelected(WorkoutEntity workout) {
    Get.toNamed(AppRoutes.workoutDetails, arguments: workout);
  }

  void onProfileTap() {
    Get.toNamed(AppRoutes.profile);
  }

  void onNotificationsTap() {
    Get.toNamed(AppRoutes.notifications);
  }

  void onActivityTap() {
    Get.toNamed(AppRoutes.activity);
  }
}
