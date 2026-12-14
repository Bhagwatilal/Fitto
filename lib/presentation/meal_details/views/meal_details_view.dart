import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_primary_button.dart';
import '../controllers/meal_details_controller.dart';

class MealDetailsView extends GetView<MealDetailsController> {
  const MealDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        final m = controller.meal.value;
        return Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Top Bar (Back, "Meal Details", Heart, 3 dots)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        FittoIconButton(
                          size: 40,
                          icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                          onPressed: () => Get.back(),
                        ),
                        Text(
                          'Meal Details',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            FittoIconButton(
                              size: 40,
                              icon: Icon(
                                controller.isFavorite.value ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                size: 20,
                                color: controller.isFavorite.value ? AppColors.coral : AppColors.textPrimary,
                              ),
                              onPressed: controller.toggleFavorite,
                            ),
                            const SizedBox(width: 8),
                            FittoIconButton(
                              size: 40,
                              icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.textPrimary),
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Large Hero Meal Photo Card
                    Container(
                      height: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        image: DecorationImage(
                          image: AssetImage(m.imagePath),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: AppColors.softCardShadow,
                      ),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 18,
                            right: 18,
                            bottom: 18,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.title,
                                        style: GoogleFonts.outfit(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        m.description,
                                        style: GoogleFonts.outfit(
                                          fontSize: 11,
                                          color: const Color(0xFFD4D8E2),
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryMint,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'High Protein',
                                              style: GoogleFonts.outfit(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.6),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'Low Carb',
                                              style: GoogleFonts.outfit(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.6),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'Healthy',
                                              style: GoogleFonts.outfit(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${m.calories} kcal',
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      Text(
                                        'per serving',
                                        style: GoogleFonts.outfit(
                                          fontSize: 9,
                                          color: const Color(0xFFBAC0CF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 4 Macros Columns in Row
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMacroColumn(
                            icon: Icons.local_fire_department_rounded,
                            iconColor: AppColors.coral,
                            value: '${m.calories} kcal',
                            label: 'Calories',
                          ),
                          _buildMacroColumn(
                            icon: Icons.eco_rounded,
                            iconColor: AppColors.primaryMint,
                            value: '${m.carbs}g',
                            label: 'Carbs',
                          ),
                          _buildMacroColumn(
                            icon: Icons.fitness_center_rounded,
                            iconColor: const Color(0xFFE879A8),
                            value: '${m.protein}g',
                            label: 'Protein',
                          ),
                          _buildMacroColumn(
                            icon: Icons.water_drop_rounded,
                            iconColor: AppColors.peach,
                            value: '${m.fats}g',
                            label: 'Fats',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Ingredients Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ingredients',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Obx(() => GestureDetector(
                          onTap: controller.cycleServings,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '${controller.servings.value} Serving${controller.servings.value > 1 ? 's' : ''}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                              ],
                            ),
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Ingredients List
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: m.ingredients.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final ing = m.ingredients[index];
                        return Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: Image.asset(ing.imagePath, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ing.name,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              ing.amount,
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${ing.calories} kcal',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Nutrition Facts Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Nutrition Facts',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Per Serving',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Nutrition Facts 8-item Grid
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildNutriItem(null, '420', 'Calories', Colors.transparent)),
                              Expanded(child: _buildNutriItem(Icons.eco_rounded, '45g', 'Carbs', AppColors.primaryMint)),
                              Expanded(child: _buildNutriItem(Icons.fitness_center_rounded, '35g', 'Protein', const Color(0xFFE879A8))),
                              Expanded(child: _buildNutriItem(Icons.water_drop_rounded, '12g', 'Fats', AppColors.peach)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _buildNutriItem(Icons.grain_rounded, '8g', 'Fiber', AppColors.lavender)),
                              Expanded(child: _buildNutriItem(Icons.inventory_2_outlined, '120mg', 'Sodium', AppColors.blueAccent)),
                              Expanded(child: _buildNutriItem(Icons.category_rounded, '4g', 'Sugars', AppColors.coral)),
                              Expanded(child: _buildNutriItem(Icons.medication_rounded, '12%', 'DV* Iron', AppColors.primaryMint)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 120), // Space for bottom button
                  ],
                ),
              ),
            ),

            // Sticky Bottom Button: "+ Add to Meal Log"
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.white.withValues(alpha: 0.0),
                      AppColors.white.withValues(alpha: 0.9),
                      AppColors.white,
                    ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: FittoPrimaryButton(
                    text: 'Add to Meal Log',
                    backgroundColor: AppColors.primaryMint,
                    textColor: AppColors.white,
                    icon: const Icon(Icons.add_rounded, color: AppColors.white, size: 20),
                    onPressed: controller.addToMealLog,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMacroColumn({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 14,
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
        ),
      ],
    );
  }

  Widget _buildNutriItem(IconData? icon, String value, String label, Color iconColor) {
    return Column(
      children: [
        if (icon != null)
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 14),
          )
        else
          const SizedBox(height: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 9,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
