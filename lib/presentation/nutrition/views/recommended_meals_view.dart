import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_search_bar.dart';
import '../../../core/widgets/fitto_pill.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../controllers/nutrition_controller.dart';

class RecommendedMealsView extends GetView<NutritionController> {
  const RecommendedMealsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                    onPressed: () => Get.back(),
                  ),
                  Text(
                    'Recommended For You',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.tune_rounded, size: 20, color: AppColors.textPrimary),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen, vertical: 6),
              child: FittoSearchBar(
                hintText: 'Search healthy recipes, meals...',
                onChanged: (val) => controller.recipeSearchQuery.value = val,
                onFilterTap: () {},
              ),
            ),
            const SizedBox(height: 8),

            // Filter Chips Carousel
            SizedBox(
              height: 38,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
                  children: controller.recipeTags.map((tag) {
                    final isSelected = controller.selectedRecipeTag.value == tag;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FittoPill(
                        label: tag,
                        isSelected: isSelected,
                        onTap: () => controller.selectedRecipeTag.value = tag,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Meals Grid / List
            Expanded(
              child: Obx(() {
                final meals = controller.filteredRecommendedMeals;

                if (meals.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.restaurant_menu_rounded, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          'No meals found',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try changing your search or filter tags',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen, vertical: 4),
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return _buildRecipeCard(meal);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeCard(MealEntity meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => controller.openMealDetails(meal),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Food Image Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Image.asset(
                      meal.imagePath,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Meal Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Tag & Favorite Heart
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryMintLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              meal.category.toUpperCase(),
                              style: GoogleFonts.outfit(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryMintDark,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Obx(() {
                            final isFav = controller.favoriteMealIds.contains(meal.id);
                            return InkWell(
                              onTap: () => controller.toggleFavoriteMeal(meal.id),
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Icon(
                                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: isFav ? AppColors.coral : AppColors.textSecondary,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Title
                      Text(
                        meal.title,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),

                      // Description
                      Text(
                        meal.description,
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Nutrients & Log Action
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${meal.calories} kcal  •  ${meal.protein}g Protein',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryMintDark,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              controller.logFood(
                                mealType: meal.category,
                                name: meal.title,
                                calories: meal.calories,
                                protein: meal.protein,
                                carbs: meal.carbs,
                                fats: meal.fats,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_rounded, size: 12, color: AppColors.textPrimary),
                                  const SizedBox(width: 2),
                                  Text(
                                    'Log',
                                    style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
