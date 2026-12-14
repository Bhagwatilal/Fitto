import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class WorkoutCategoryItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bgColor;
  final Color iconBg;
  final Color iconColor;
  final String imageAsset;
  final String category;
  final String difficulty;
  final int durationMinutes;

  const WorkoutCategoryItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bgColor,
    required this.iconBg,
    required this.iconColor,
    required this.imageAsset,
    this.category = 'All',
    this.difficulty = 'All Levels',
    this.durationMinutes = 20,
  });
}

class WorkoutsController extends GetxController {
  final selectedCategory = 'All'.obs;
  final selectedDifficulty = 'All'.obs;
  final selectedDuration = 'All'.obs;
  final searchQuery = ''.obs;

  final categories = [
    'All',
    'Strength',
    'Cardio',
    'HIIT',
    'Yoga',
    'Abs & Core',
    'Full Body',
    'Flexibility',
    'Sports',
  ];

  final difficulties = ['All', 'Beginner', 'Intermediate', 'Advanced'];

  final durations = ['All', '< 20 mins', '20-30 mins', '30+ mins'];

  final List<WorkoutCategoryItem> allCategoryCards = const [
    WorkoutCategoryItem(
      title: 'Strength Training',
      subtitle: 'Build muscle and gain strength.',
      icon: Icons.fitness_center_rounded,
      bgColor: AppColors.primaryMintLight,
      iconBg: Color(0xFFC7F3E1),
      iconColor: AppColors.primaryMintDark,
      imageAsset: AppAssets.catStrength,
      category: 'Strength',
      difficulty: 'Intermediate',
      durationMinutes: 35,
    ),
    WorkoutCategoryItem(
      title: 'Cardio',
      subtitle: 'Burn calories and improve endurance.',
      icon: Icons.directions_run_rounded,
      bgColor: AppColors.peachLight,
      iconBg: Color(0xFFFFDEC9),
      iconColor: AppColors.peach,
      imageAsset: AppAssets.catCardio,
      category: 'Cardio',
      difficulty: 'Beginner',
      durationMinutes: 25,
    ),
    WorkoutCategoryItem(
      title: 'Yoga',
      subtitle: 'Increase flexibility and find balance.',
      icon: Icons.spa_outlined,
      bgColor: AppColors.lavenderLight,
      iconBg: Color(0xFFE2D6F6),
      iconColor: AppColors.lavender,
      imageAsset: AppAssets.catYoga,
      category: 'Yoga',
      difficulty: 'All Levels',
      durationMinutes: 20,
    ),
    WorkoutCategoryItem(
      title: 'HIIT',
      subtitle: 'High intensity workouts for faster results.',
      icon: Icons.local_fire_department_rounded,
      bgColor: AppColors.coralLight,
      iconBg: Color(0xFFFFD4D4),
      iconColor: AppColors.coral,
      imageAsset: AppAssets.catHiit,
      category: 'HIIT',
      difficulty: 'Advanced',
      durationMinutes: 20,
    ),
    WorkoutCategoryItem(
      title: 'Abs & Core',
      subtitle: 'Build a stronger core.',
      icon: Icons.shield_outlined,
      bgColor: Color(0xFFFFFBEB),
      iconBg: Color(0xFFFEF08A),
      iconColor: Color(0xFFB45309),
      imageAsset: AppAssets.catAbs,
      category: 'Abs & Core',
      difficulty: 'Intermediate',
      durationMinutes: 15,
    ),
    WorkoutCategoryItem(
      title: 'Full Body',
      subtitle: 'Complete workouts for overall fitness.',
      icon: Icons.accessibility_new_rounded,
      bgColor: Color(0xFFE6FAF3),
      iconBg: Color(0xFFB2F2DB),
      iconColor: AppColors.primaryMintDark,
      imageAsset: AppAssets.catFullbody,
      category: 'Full Body',
      difficulty: 'Intermediate',
      durationMinutes: 30,
    ),
    WorkoutCategoryItem(
      title: 'Mobility & Stretching',
      subtitle: 'Improve flexibility and reduce injury risk.',
      icon: Icons.sports_gymnastics_rounded,
      bgColor: AppColors.blueLight,
      iconBg: Color(0xFFCEE4FF),
      iconColor: AppColors.blueAccent,
      imageAsset: AppAssets.catMobility,
      category: 'Flexibility',
      difficulty: 'Beginner',
      durationMinutes: 18,
    ),
    WorkoutCategoryItem(
      title: 'Sports Training',
      subtitle: 'Enhance skills and performance.',
      icon: Icons.sports_basketball_rounded,
      bgColor: Color(0xFFF3E8FF),
      iconBg: Color(0xFFE9D5FF),
      iconColor: Color(0xFF7E22CE),
      imageAsset: AppAssets.catSports,
      category: 'Sports',
      difficulty: 'Intermediate',
      durationMinutes: 30,
    ),
  ];

  bool get hasActiveFilters =>
      selectedCategory.value != 'All' ||
      selectedDifficulty.value != 'All' ||
      selectedDuration.value != 'All' ||
      searchQuery.value.trim().isNotEmpty;

  void selectCategory(String cat) {
    selectedCategory.value = cat;
  }

  void selectDifficulty(String diff) {
    selectedDifficulty.value = diff;
  }

  void selectDuration(String dur) {
    selectedDuration.value = dur;
  }

  void resetFilters() {
    selectedCategory.value = 'All';
    selectedDifficulty.value = 'All';
    selectedDuration.value = 'All';
    searchQuery.value = '';
  }

  List<WorkoutCategoryItem> get filteredCategoryCards {
    final cat = selectedCategory.value;
    final diff = selectedDifficulty.value;
    final dur = selectedDuration.value;
    final query = searchQuery.value.trim().toLowerCase();

    return allCategoryCards.where((item) {
      // Search query filter
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);

      if (!matchesQuery) return false;

      // Category filter
      if (cat != 'All') {
        final itemCat = item.category.toLowerCase();
        final filterCat = cat.toLowerCase();
        if (filterCat == 'strength' && !itemCat.contains('strength'))
          return false;
        if (filterCat == 'cardio' && !itemCat.contains('cardio')) return false;
        if (filterCat == 'hiit' && !itemCat.contains('hiit')) return false;
        if (filterCat == 'yoga' && !itemCat.contains('yoga')) return false;
        if ((filterCat == 'abs & core' || filterCat == 'core') &&
            !itemCat.contains('core'))
          return false;
        if (filterCat == 'full body' && !itemCat.contains('full body'))
          return false;
        if (filterCat == 'flexibility' &&
            !(itemCat.contains('flexibility') || itemCat.contains('yoga')))
          return false;
        if ((filterCat == 'sports' || filterCat == 'sport') &&
            !itemCat.contains('sport'))
          return false;
      }

      // Difficulty filter
      if (diff != 'All') {
        if (item.difficulty != 'All Levels' &&
            item.difficulty.toLowerCase() != diff.toLowerCase()) {
          return false;
        }
      }

      // Duration filter
      if (dur != 'All') {
        if (dur == '< 20 mins' && item.durationMinutes >= 20) return false;
        if (dur == '20-30 mins' &&
            (item.durationMinutes < 20 || item.durationMinutes > 30))
          return false;
        if (dur == '30+ mins' && item.durationMinutes < 30) return false;
      }

      return true;
    }).toList();
  }

  void onSelectCard(WorkoutCategoryItem item) {
    Get.toNamed(AppRoutes.workoutDetails, arguments: item.title);
  }
}
