import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../../../core/widgets/fitto_search_bar.dart';
import '../../../core/widgets/fitto_pill.dart';
import '../../../core/widgets/fitto_section_header.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../controllers/nutrition_controller.dart';

class NutritionView extends GetView<NutritionController> {
  final bool isEmbedded;
  const NutritionView({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: isEmbedded ? null : const FittoBottomNavigation(currentIndex: 2),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Top Bar: Fitto Logo on left, Search input with Barcode button
              const FittoLogo(fontSize: 26),
              const SizedBox(height: 12),

              // Search Bar with Barcode Scanner Icon
              FittoSearchBar(
                hintText: 'Search food...',
                trailingIcon: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: AppColors.primaryMintDark,
                  size: 20,
                ),
                onFilterTap: () => _showBarcodeScannerSheet(context),
              ),
              const SizedBox(height: 16),

              // Title: "Nutrition", "Eat better, live healthier"
              Text(
                'Nutrition',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Eat better, live healthier',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),

              // Tabs (Today, Meal Plan, Recipes, Nutrition Facts)
              SizedBox(
                height: 38,
                child: Obx(
                  () => ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: controller.tabs.map((tab) {
                      final isSelected = controller.selectedTab.value == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FittoPill(
                          label: tab,
                          isSelected: isSelected,
                          onTap: () {
                            controller.selectTab(tab);
                            if (tab == 'Recipes') {
                              Get.toNamed(AppRoutes.recommendedMeals);
                            } else if (tab == 'Meal Plan') {
                              Get.toNamed(AppRoutes.mealLog);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Dynamic Tab View Body (Today vs Nutrition Facts)
              Obx(() {
                if (controller.selectedTab.value == 'Nutrition Facts') {
                  return _buildNutritionFactsView(context);
                }
                return _buildTodayView(context);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Today's Calories Hero Card
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8FBF4),
                Color(0xFFD6F6EA),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Stack(
            children: [
              // Healthy Salad Bowl Image on right
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Image.asset(
                  AppAssets.nutritionSaladHero,
                  fit: BoxFit.fitHeight,
                  alignment: Alignment.centerRight,
                ),
              ),

              // Left Details
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Calories",
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Obx(() {
                      final cals = controller.caloriesConsumed.value;
                      final goal = controller.calorieGoal.value;
                      final progress = (cals / (goal > 0 ? goal : 1)).clamp(0.0, 1.0);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '$cals ',
                                  style: GoogleFonts.outfit(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                TextSpan(
                                  text: '/ $goal kcal',
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 145,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 7,
                                backgroundColor: const Color(0xFFC7EFE0),
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryMint),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 3 Macros
                          Row(
                            children: [
                              _buildMacroStat(
                                icon: Icons.eco_rounded,
                                iconColor: AppColors.primaryMint,
                                name: 'Carbs',
                                value: '${controller.carbs.value}g',
                                target: '/ ${controller.carbsGoal.value}g',
                              ),
                              const SizedBox(width: 8),
                              _buildMacroStat(
                                icon: Icons.fitness_center_rounded,
                                iconColor: const Color(0xFFE879A8),
                                name: 'Protein',
                                value: '${controller.protein.value}g',
                                target: '/ ${controller.proteinGoal.value}g',
                              ),
                              const SizedBox(width: 8),
                              _buildMacroStat(
                                icon: Icons.water_drop_rounded,
                                iconColor: AppColors.peach,
                                name: 'Fats',
                                value: '${controller.fats.value}g',
                                target: '/ ${controller.fatsGoal.value}g',
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // "Log Your Meal" Header
        FittoSectionHeader(
          title: 'Log Your Meal',
          actionText: 'See All',
          onActionTap: () => Get.toNamed(AppRoutes.mealLog),
        ),
        const SizedBox(height: 6),

        // 4 Meal Logging Cards Row
        Row(
          children: [
            Expanded(
              child: _buildMealCard(
                icon: Icons.wb_sunny_outlined,
                iconColor: AppColors.peach,
                title: 'Breakfast',
                calories: '0',
                target: '/ 500 kcal',
                imageAsset: AppAssets.mealBreakfast,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMealCard(
                icon: Icons.wb_sunny_rounded,
                iconColor: AppColors.yellowAccent,
                title: 'Lunch',
                calories: '320',
                target: '/ 700 kcal',
                imageAsset: AppAssets.mealLunch,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMealCard(
                icon: Icons.nights_stay_rounded,
                iconColor: AppColors.lavender,
                title: 'Dinner',
                calories: '0',
                target: '/ 600 kcal',
                imageAsset: AppAssets.mealDinner,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMealCard(
                icon: Icons.bakery_dining_rounded,
                iconColor: AppColors.coral,
                title: 'Snacks',
                calories: '0',
                target: '/ 200 kcal',
                imageAsset: AppAssets.mealSnacks,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // "Recommended for You" Header
        FittoSectionHeader(
          title: 'Recommended for You',
          actionText: 'See All',
          onActionTap: () => Get.toNamed(AppRoutes.recommendedMeals),
        ),
        const SizedBox(height: 6),

        // Recommended Meals Horizontal List
        SizedBox(
          height: 190,
          child: Obx(
            () => ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: controller.recommendedMeals.map((meal) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildRecommendedMealCard(meal),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Nutrition Insights Header
        FittoSectionHeader(
          title: 'Nutrition Insights',
          actionText: 'See Details',
          onActionTap: () => Get.toNamed(AppRoutes.nutritionInsights),
        ),
        const SizedBox(height: 6),

        // Nutrition Insights Row
        Obx(() {
          final goal = controller.calorieGoal.value;
          final consumed = controller.caloriesConsumed.value;
          final remPercent = controller.goalRemainingPercent;

          return Row(
            children: [
              Expanded(
                child: _buildInsightCard(
                  icon: Icons.bar_chart_rounded,
                  iconColor: AppColors.primaryMintDark,
                  iconBg: AppColors.primaryMintLight,
                  value: '$goal',
                  label: 'Daily Goal',
                  hasEdit: true,
                  onTap: () => Get.toNamed(AppRoutes.nutritionInsights),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildInsightCard(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.coral,
                  iconBg: AppColors.coralLight,
                  value: '$consumed',
                  label: 'Calories Consumed',
                  onTap: () => Get.toNamed(AppRoutes.nutritionInsights),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildInsightCard(
                  icon: Icons.pie_chart_rounded,
                  iconColor: AppColors.blueAccent,
                  iconBg: AppColors.blueLight,
                  value: '$remPercent%',
                  label: 'Goal Remaining',
                  onTap: () => Get.toNamed(AppRoutes.nutritionInsights),
                ),
              ),
            ],
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMacroStat({
    required IconData icon,
    required Color iconColor,
    required String name,
    required String value,
    required String target,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 12),
        ),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                height: 1.1,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.15,
              ),
            ),
            Text(
              target,
              style: GoogleFonts.outfit(
                fontSize: 8.5,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMealCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String calories,
    required String target,
    required String imageAsset,
  }) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.mealLog),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$calories ',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(
                      text: target,
                      style: GoogleFonts.outfit(
                        fontSize: 8,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: SizedBox(
                    width: 58,
                    height: 58,
                    child: Image.asset(imageAsset, fit: BoxFit.cover),
                  ),
                ),
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryMintLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: AppColors.primaryMintDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedMealCard(MealEntity meal) {
    return GestureDetector(
      onTap: () => controller.openMealDetails(meal),
      child: Container(
        width: 175,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 105,
                    width: double.infinity,
                    child: Image.asset(meal.imagePath, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Obx(() {
                    final isFav = controller.favoriteMealIds.contains(meal.id);
                    return InkWell(
                      onTap: () => controller.toggleFavoriteMeal(meal.id),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: isFav ? AppColors.coral : AppColors.white,
                          size: 16,
                        ),
                      ),
                    );
                  }),
                ),
                if (meal.tags.isNotEmpty)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryMintLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        meal.tags.first,
                        style: GoogleFonts.outfit(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryMintDark,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              meal.title,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${meal.calories} kcal  |  ${meal.protein}g Protein',
              style: GoogleFonts.outfit(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String value,
    required String label,
    bool hasEdit = false,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              if (hasEdit)
                const Icon(
                  Icons.edit_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
          ),
        ],
      ),
    ),
  ),
),
);
  }

  // ── Nutrition Facts View ──
  Widget _buildNutritionFactsView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Reference Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8FBF4),
                Color(0xFFD6F6EA),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryMint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: AppColors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nutrition Facts & Food Guide',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Reference values & whole food nutrient breakdown (100g)',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildQuickRefBadge('Protein', '4 kcal/g', const Color(0xFFE879A8)),
                  _buildQuickRefBadge('Carbs', '4 kcal/g', AppColors.primaryMintDark),
                  _buildQuickRefBadge('Healthy Fats', '9 kcal/g', AppColors.peach),
                  _buildQuickRefBadge('Fiber', '30g/day', AppColors.yellowAccent),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Search in Food Database
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textPrimary),
                  onChanged: (val) => controller.nutritionFactsSearchQuery.value = val,
                  decoration: InputDecoration(
                    hintText: 'Search food (e.g. Chicken, Oats, Salmon)...',
                    hintStyle: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Obx(() {
                if (controller.nutritionFactsSearchQuery.value.isNotEmpty) {
                  return GestureDetector(
                    onTap: () => controller.nutritionFactsSearchQuery.value = '',
                    child: const Icon(Icons.clear_rounded, size: 16, color: AppColors.textSecondary),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Category Pills Row
        SizedBox(
          height: 34,
          child: Obx(
            () => ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: controller.nutritionFactCategories.map((cat) {
                final isSelected = controller.selectedNutritionFactCategory.value == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => controller.selectedNutritionFactCategory.value = cat,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryMint : AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.primaryMint : const Color(0xFFE2E8F0),
                        ),
                        boxShadow: isSelected ? AppColors.softCardShadow : null,
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Filtered Food Nutrition Cards List
        Obx(() {
          final items = controller.filteredNutritionFacts;
          if (items.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: Column(
                children: [
                  const Icon(Icons.search_off_rounded, size: 42, color: AppColors.textSecondary),
                  const SizedBox(height: 8),
                  Text(
                    'No food items match your filter',
                    style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final food = items[index];
              return _buildNutritionFactCard(context, food);
            },
          );
        }),
        const SizedBox(height: 20),

        // FDA 5/20 Rule Educational Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.yellowAccent),
                  const SizedBox(width: 8),
                  Text(
                    'FDA 5/20 Rule for Nutrition Labels',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '• 5% Daily Value or less is considered LOW in that nutrient.\n• 20% Daily Value or more is considered HIGH in that nutrient.\n• Aim low for Saturated Fat, Sodium & Added Sugars; aim high for Dietary Fiber, Protein, Calcium & Potassium.',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildQuickRefBadge(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w800, color: color),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionFactCard(BuildContext context, FoodNutritionFact food) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: food.tagColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(food.icon, color: food.tagColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            food.name,
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryMintLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${food.calories} kcal',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryMintDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${food.category} • ${food.servingSize}',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4 Macro pills
          Row(
            children: [
              _buildMacroChip('Protein', '${food.protein}g', const Color(0xFFE879A8)),
              const SizedBox(width: 6),
              _buildMacroChip('Carbs', '${food.carbs}g', AppColors.primaryMintDark),
              const SizedBox(width: 6),
              _buildMacroChip('Fats', '${food.fats}g', AppColors.peach),
              const SizedBox(width: 6),
              _buildMacroChip('Fiber', '${food.fiber}g', AppColors.yellowAccent),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            food.highlights,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: const Color(0xFF64748B),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showNutritionLabelDialog(context, food),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.receipt_long_rounded, size: 14, color: AppColors.textPrimary),
                        const SizedBox(width: 5),
                        Text(
                          'FDA Label',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.primaryMint,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => _showQuickLogDialog(context, food),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_rounded, size: 14, color: AppColors.white),
                        const SizedBox(width: 4),
                        Text(
                          'Log Food',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroChip(String label, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              val,
              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w800, color: color),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  // ── Food Barcode Scanner Sheet ──
  void _showBarcodeScannerSheet(BuildContext context) {
    BarcodeProduct? detectedProduct;
    String selectedMeal = 'Lunch';
    double servings = 1.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setScannerState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryMintLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primaryMintDark, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Food Barcode Scanner',
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Point camera at UPC/EAN barcode to log food',
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Camera Scanner Viewfinder Box
                    Container(
                      height: 190,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Viewfinder Border Brackets
                          Container(
                            width: 170,
                            height: 120,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.primaryMint,
                                width: 2.5,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.qr_code_2_rounded,
                                size: 56,
                                color: Color(0x66FFFFFF),
                              ),
                            ),
                          ),

                          // Scanner Red/Mint Laser Line
                          Positioned(
                            top: 85,
                            child: Container(
                              width: 155,
                              height: 2,
                              decoration: BoxDecoration(
                                color: AppColors.primaryMint,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryMint.withValues(alpha: 0.9),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Status text at bottom of viewfinder
                          Positioned(
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                detectedProduct == null
                                    ? 'Scanning for barcode...'
                                    : 'Barcode Detected: ${detectedProduct!.barcode}',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  color: AppColors.primaryMint,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Demo / Quick Scan Chips
                    Text(
                      'Simulate Scan (Tap a packaged food):',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: controller.barcodeProducts.map((prod) {
                          final isSelected = detectedProduct?.barcode == prod.barcode;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Material(
                              color: isSelected ? AppColors.primaryMintLight : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  setScannerState(() {
                                    detectedProduct = prod;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primaryMint : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(prod.icon, size: 14, color: isSelected ? AppColors.primaryMintDark : AppColors.textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        prod.name.split(' ').take(2).join(' '),
                                        style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                          color: isSelected ? AppColors.primaryMintDark : AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Detected Product Card
                    if (detectedProduct != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF8),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.primaryMint.withValues(alpha: 0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.primaryMintDark),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Verified FDA Database Item',
                                            style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryMintDark),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        detectedProduct!.name,
                                        style: GoogleFonts.outfit(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${detectedProduct!.brand} • ${detectedProduct!.serving}',
                                        style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryMint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${(detectedProduct!.calories * servings).round()} kcal',
                                    style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildMacroPreviewMini('Protein', '${(detectedProduct!.protein * servings).round()}g', const Color(0xFFE879A8)),
                                _buildMacroPreviewMini('Carbs', '${(detectedProduct!.carbs * servings).round()}g', AppColors.primaryMintDark),
                                _buildMacroPreviewMini('Fats', '${(detectedProduct!.fats * servings).round()}g', AppColors.peach),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Meal Type Selector
                            Text(
                              'Add to Meal:',
                              style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: ['Breakfast', 'Lunch', 'Dinner', 'Snacks'].map((meal) {
                                final isMealSel = selectedMeal == meal;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: GestureDetector(
                                      onTap: () => setScannerState(() => selectedMeal = meal),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isMealSel ? AppColors.textPrimary : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          meal,
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            fontWeight: isMealSel ? FontWeight.w800 : FontWeight.w600,
                                            color: isMealSel ? AppColors.white : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),

                            // Log button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryMint,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  controller.logFood(
                                    mealType: selectedMeal,
                                    name: detectedProduct!.name,
                                    calories: (detectedProduct!.calories * servings).round(),
                                    protein: (detectedProduct!.protein * servings).round(),
                                    carbs: (detectedProduct!.carbs * servings).round(),
                                    fats: (detectedProduct!.fats * servings).round(),
                                  );
                                  Navigator.of(sheetContext).pop();
                                },
                                child: Text(
                                  'Log ${(detectedProduct!.calories * servings).round()} kcal to $selectedMeal',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Helper prompt if no product selected
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tap any demo product above or align a barcode in the viewfinder to view verified nutrition facts.',
                                style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMacroPreviewMini(String label, String val, Color color) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(val, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }

  // ── FDA Style Nutrition Facts Label Dialog ──
  void _showNutritionLabelDialog(BuildContext context, FoodNutritionFact food) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Nutrition Facts',
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                  Text(
                    'Serving Size: ${food.servingSize}',
                    style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                  const Divider(thickness: 6, color: Colors.black),
                  Text(
                    'Amount Per Serving',
                    style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black54),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Calories',
                        style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.black),
                      ),
                      Text(
                        '${food.calories}',
                        style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black),
                      ),
                    ],
                  ),
                  const Divider(thickness: 4, color: Colors.black),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '% Daily Value *',
                      style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black87),
                    ),
                  ),
                  const Divider(thickness: 1, color: Colors.black26),
                  _buildNutritionRow('Total Fat', '${food.fats}g', '${((food.fats / 78) * 100).round()}%', isBold: true),
                  const Divider(thickness: 1, color: Colors.black12),
                  _buildNutritionRow('Sodium', '${food.sodium.toInt()}mg', '${((food.sodium / 2300) * 100).round()}%', isBold: true),
                  const Divider(thickness: 1, color: Colors.black12),
                  _buildNutritionRow('Total Carbohydrate', '${food.carbs}g', '${((food.carbs / 275) * 100).round()}%', isBold: true),
                  const Divider(thickness: 1, color: Colors.black12),
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0),
                    child: _buildNutritionRow('Dietary Fiber', '${food.fiber}g', '${((food.fiber / 28) * 100).round()}%'),
                  ),
                  const Divider(thickness: 1, color: Colors.black12),
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0),
                    child: _buildNutritionRow('Total Sugars', '${food.sugar}g', ''),
                  ),
                  const Divider(thickness: 1, color: Colors.black12),
                  _buildNutritionRow('Protein', '${food.protein}g', '${((food.protein / 50) * 100).round()}%', isBold: true),
                  const Divider(thickness: 6, color: Colors.black),
                  _buildNutritionRow('Calcium', '${food.calciumPercent}%', ''),
                  const Divider(thickness: 1, color: Colors.black12),
                  _buildNutritionRow('Iron', '${food.ironPercent}%', ''),
                  const Divider(thickness: 1, color: Colors.black12),
                  _buildNutritionRow('Potassium', '${food.potassium.toInt()}mg', '${((food.potassium / 4700) * 100).round()}%'),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMint,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        _showQuickLogDialog(context, food);
                      },
                      child: Text(
                        'Log ${food.name}',
                        style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNutritionRow(String label, String val, String percent, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                val,
                style: GoogleFonts.outfit(fontSize: 12, fontWeight: isBold ? FontWeight.w700 : FontWeight.w400, color: Colors.black87),
              ),
            ],
          ),
          if (percent.isNotEmpty)
            Text(
              percent,
              style: GoogleFonts.outfit(fontSize: 12, fontWeight: isBold ? FontWeight.w800 : FontWeight.w600, color: Colors.black),
            ),
        ],
      ),
    );
  }

  // ── Quick Log Dialog for Nutrition Facts ──
  void _showQuickLogDialog(BuildContext context, FoodNutritionFact food) {
    String selectedMeal = 'Lunch';
    double factor = 1.0;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setLogState) {
            final cals = (food.calories * factor).round();
            final p = (food.protein * factor).round();
            final c = (food.carbs * factor).round();
            final f = (food.fats * factor).round();

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Log to Daily Diary',
                            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                          Text(
                            food.name,
                            style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.primaryMintLight, borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          '$cals kcal',
                          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryMintDark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Select Meal:', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(
                    children: ['Breakfast', 'Lunch', 'Dinner', 'Snacks'].map((meal) {
                      final isSelected = selectedMeal == meal;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () => setLogState(() => selectedMeal = meal),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primaryMint : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                meal,
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? AppColors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text('Portion Size:', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(
                    children: [0.5, 1.0, 1.5, 2.0].map((mul) {
                      final isSelected = factor == mul;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () => setLogState(() => factor = mul),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.textPrimary : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${mul}x',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? AppColors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMint,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        controller.logFood(
                          mealType: selectedMeal,
                          name: food.name,
                          calories: cals,
                          protein: p,
                          carbs: c,
                          fats: f,
                        );
                        Navigator.of(sheetContext).pop();
                      },
                      child: Text(
                        'Add to $selectedMeal',
                        style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
