import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../controllers/nutrition_controller.dart';

class MealLogView extends GetView<NutritionController> {
  const MealLogView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Top Bar: Back button, Title, Calendar Date Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                    onPressed: () => Get.back(),
                  ),
                  Column(
                    children: [
                      Text(
                        'Daily Meal Log',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Obx(
                        () => Text(
                          controller.selectedDate.value,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.calendar_month_outlined, size: 20, color: AppColors.textPrimary),
                    onPressed: () {
                      Get.snackbar(
                        'Date Selected',
                        'Showing meal logs for ${controller.selectedDate.value}',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColors.primaryMintDark,
                        colorText: AppColors.white,
                        duration: const Duration(seconds: 1),
                        margin: const EdgeInsets.all(16),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Daily Calorie & Macro Summary Card
              _buildDailySummaryCard(),
              const SizedBox(height: 20),

              // Meal Categories Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Meals Today',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '4 Categories',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 4 Meal Category Sections
              _buildMealSection(
                title: 'Breakfast',
                icon: Icons.wb_sunny_outlined,
                iconColor: AppColors.peach,
                goalCalories: 500,
                quickSuggestions: [
                  {'name': 'Oatmeal & Berries', 'cals': 220, 'protein': 8, 'carbs': 38, 'fats': 4},
                  {'name': '2 Boiled Eggs & Toast', 'cals': 210, 'protein': 14, 'carbs': 18, 'fats': 8},
                ],
              ),
              const SizedBox(height: 14),

              _buildMealSection(
                title: 'Lunch',
                icon: Icons.wb_sunny_rounded,
                iconColor: AppColors.yellowAccent,
                goalCalories: 700,
                quickSuggestions: [
                  {'name': 'Brown Rice & Paneer', 'cals': 350, 'protein': 18, 'carbs': 42, 'fats': 12},
                  {'name': 'Avocado Chicken Wrap', 'cals': 390, 'protein': 26, 'carbs': 34, 'fats': 14},
                ],
              ),
              const SizedBox(height: 14),

              _buildMealSection(
                title: 'Dinner',
                icon: Icons.nights_stay_rounded,
                iconColor: AppColors.lavender,
                goalCalories: 600,
                quickSuggestions: [
                  {'name': 'Quinoa Garden Salad', 'cals': 280, 'protein': 12, 'carbs': 38, 'fats': 8},
                  {'name': 'Steamed Veggies & Tofu', 'cals': 240, 'protein': 20, 'carbs': 18, 'fats': 9},
                ],
              ),
              const SizedBox(height: 14),

              _buildMealSection(
                title: 'Snacks',
                icon: Icons.bakery_dining_rounded,
                iconColor: AppColors.coral,
                goalCalories: 200,
                quickSuggestions: [
                  {'name': 'Berry Protein Smoothie', 'cals': 180, 'protein': 15, 'carbs': 22, 'fats': 2},
                  {'name': 'Handful of Almonds', 'cals': 160, 'protein': 6, 'carbs': 6, 'fats': 14},
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailySummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Obx(() {
        final consumed = controller.caloriesConsumed.value;
        final goal = controller.calorieGoal.value;
        final remaining = (goal - consumed).clamp(0, 99999);
        final progress = (consumed / (goal > 0 ? goal : 1)).clamp(0.0, 1.0);

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calories Consumed',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$consumed ',
                            style: GoogleFonts.outfit(
                              fontSize: 32,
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
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$remaining',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryMintDark,
                        ),
                      ),
                      Text(
                        'kcal left',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color(0xFFC7EFE0),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryMint),
              ),
            ),
            const SizedBox(height: 18),

            // Macros Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem(
                  label: 'Carbs',
                  value: '${controller.carbs.value}g',
                  goal: '/ ${controller.carbsGoal.value}g',
                  color: AppColors.primaryMint,
                  icon: Icons.eco_rounded,
                ),
                _buildMacroItem(
                  label: 'Protein',
                  value: '${controller.protein.value}g',
                  goal: '/ ${controller.proteinGoal.value}g',
                  color: const Color(0xFFE879A8),
                  icon: Icons.fitness_center_rounded,
                ),
                _buildMacroItem(
                  label: 'Fats',
                  value: '${controller.fats.value}g',
                  goal: '/ ${controller.fatsGoal.value}g',
                  color: AppColors.peach,
                  icon: Icons.water_drop_rounded,
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMacroItem({
    required String label,
    required String value,
    required String goal,
    required Color color,
    required IconData icon,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextSpan(
                    text: ' $goal',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMealSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required int goalCalories,
    required List<Map<String, dynamic>> quickSuggestions,
  }) {
    return Obx(() {
      final foods = controller.foodsForMealType(title);
      final currentCals = controller.caloriesForMealType(title);

      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: iconColor, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '$currentCals / $goalCalories kcal',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: currentCals > 0 ? AppColors.primaryMintDark : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddFoodDialog(title),
                    icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.primaryMintDark),
                    label: Text(
                      'Add Food',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryMintDark,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primaryMintLight,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),

              // Logged Items List
              if (foods.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),
                ...foods.map((food) => _buildLoggedFoodTile(food)),
              ],

              // Quick Add Suggestions
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: quickSuggestions.map((sug) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      controller.logFood(
                        mealType: title,
                        name: sug['name'] as String,
                        calories: sug['cals'] as int,
                        protein: sug['protein'] as int,
                        carbs: sug['carbs'] as int,
                        fats: sug['fats'] as int,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_circle_outline_rounded, size: 12, color: AppColors.primaryMintDark),
                          const SizedBox(width: 4),
                          Text(
                            '${sug['name']} (${sug['cals']} kcal)',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildLoggedFoodTile(LoggedFoodItem food) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${food.protein}g Protein • ${food.carbs}g Carbs • ${food.fats}g Fats • ${food.time}',
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Text(
                '${food.calories} kcal',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryMintDark,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                onPressed: () => controller.removeFood(food),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddFoodDialog(String mealType) {
    final nameCtrl = TextEditingController();
    final calsCtrl = TextEditingController();
    final proteinCtrl = TextEditingController(text: '10');
    final carbsCtrl = TextEditingController(text: '20');

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Log $mealType Food',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Food Name',
                  hintText: 'e.g. Scrambled Eggs with Avocado',
                  labelStyle: GoogleFonts.outfit(fontSize: 13),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: calsCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Calories (kcal)',
                  hintText: 'e.g. 250',
                  labelStyle: GoogleFonts.outfit(fontSize: 13),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: proteinCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Protein (g)',
                        labelStyle: GoogleFonts.outfit(fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: carbsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Carbs (g)',
                        labelStyle: GoogleFonts.outfit(fontSize: 13),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.outfit(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryMint,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      final cals = int.tryParse(calsCtrl.text.trim()) ?? 0;
                      final protein = int.tryParse(proteinCtrl.text.trim()) ?? 0;
                      final carbs = int.tryParse(carbsCtrl.text.trim()) ?? 0;

                      if (name.isNotEmpty && cals > 0) {
                        controller.logFood(
                          mealType: mealType,
                          name: name,
                          calories: cals,
                          protein: protein,
                          carbs: carbs,
                        );
                        Get.back();
                      }
                    },
                    child: Text(
                      'Save Log',
                      style: GoogleFonts.outfit(color: AppColors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
