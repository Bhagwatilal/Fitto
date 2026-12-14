import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../controllers/settings_controller.dart';

class SettingsBottomSheets {
  SettingsBottomSheets._();

  // Helper decoration for sheet modal
  static BoxDecoration get _sheetDecoration => const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      );

  static Widget _buildDragHandle() {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  // ==========================================
  // 1. FITNESS GOALS SHEET
  // ==========================================
  static void showFitnessGoals(BuildContext context, SettingsController controller) {
    String selectedGoal = controller.fitnessGoal.value;
    int selectedDays = controller.targetDays.value;
    int selectedCalories = controller.dailyCalories.value;
    double selectedWeight = controller.targetWeight.value;

    final goalsList = [
      {'title': 'Build Muscle', 'icon': '🏋️‍♂️', 'desc': 'Hypertrophy & strength gains'},
      {'title': 'Fat Loss & Shred', 'icon': '🏃', 'desc': 'Calorie deficit & stamina'},
      {'title': 'Stay Fit & Healthy', 'icon': '🌟', 'desc': 'Daily wellness & energy'},
      {'title': 'Endurance & Stamina', 'icon': '⚡', 'desc': 'Cardio performance'},
      {'title': 'Flexibility & Mobility', 'icon': '🧘', 'desc': 'Posture & joint health'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              decoration: _sheetDecoration,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDragHandle(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Fitness Goals',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 22),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    'Customize your fitness objective and weekly routine',
                    style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRIMARY OBJECTIVE',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...goalsList.map((g) {
                            final isSel = selectedGoal == g['title'];
                            return GestureDetector(
                              onTap: () => setState(() => selectedGoal = g['title'] as String),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSel ? AppColors.primaryMintLight : const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSel ? AppColors.primaryMint : const Color(0xFFEEF0F4),
                                    width: isSel ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(g['icon'] as String, style: const TextStyle(fontSize: 22)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            g['title'] as String,
                                            style: GoogleFonts.outfit(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: isSel ? AppColors.primaryMintDark : AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            g['desc'] as String,
                                            style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSel)
                                      const Icon(Icons.check_circle_rounded, color: AppColors.primaryMint, size: 20)
                                    else
                                      const Icon(Icons.circle_outlined, color: Color(0xFFD1D5DB), size: 20),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          Text(
                            'WEEKLY WORKOUT DAYS',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [3, 4, 5, 6, 7].map((d) {
                              final isSel = selectedDays == d;
                              return GestureDetector(
                                onTap: () => setState(() => selectedDays = d),
                                child: Container(
                                  width: 54,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSel ? AppColors.primaryMint : const Color(0xFFF3F4F7),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$d',
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: isSel ? AppColors.black : AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'days',
                                        style: GoogleFonts.outfit(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: isSel ? AppColors.black.withValues(alpha: 0.7) : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'DAILY CALORIE TARGET',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [1800, 2000, 2100, 2300, 2500].map((c) {
                              final isSel = selectedCalories == c;
                              return ChoiceChip(
                                label: Text('$c kcal'),
                                selected: isSel,
                                selectedColor: AppColors.primaryMint,
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? AppColors.black : AppColors.textPrimary,
                                ),
                                onSelected: (_) => setState(() => selectedCalories = c),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'TARGET WEIGHT (KG)',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              IconButton.filled(
                                style: IconButton.styleFrom(backgroundColor: const Color(0xFFF3F4F7)),
                                icon: const Icon(Icons.remove, color: AppColors.textPrimary),
                                onPressed: () {
                                  if (selectedWeight > 40) {
                                    setState(() => selectedWeight -= 0.5);
                                  }
                                },
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFE5E7EB)),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${selectedWeight.toStringAsFixed(1)} kg',
                                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              IconButton.filled(
                                style: IconButton.styleFrom(backgroundColor: const Color(0xFFF3F4F7)),
                                icon: const Icon(Icons.add, color: AppColors.textPrimary),
                                onPressed: () {
                                  if (selectedWeight < 200) {
                                    setState(() => selectedWeight += 0.5);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMint,
                        foregroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        controller.updateFitnessGoals(
                          goal: selectedGoal,
                          days: selectedDays,
                          calories: selectedCalories,
                          weight: selectedWeight,
                        );
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Save Fitness Goals',
                        style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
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

  // ==========================================
  // 2. NUTRITION PREFERENCES SHEET
  // ==========================================
  static void showNutritionPreferences(BuildContext context, SettingsController controller) {
    String selectedDiet = controller.dietType.value;
    int selectedMeals = controller.mealsPerDay.value;
    double selectedWater = controller.waterTargetLiters.value;
    List<String> selectedAllergies = List<String>.from(controller.allergies);

    final diets = [
      {'title': 'High Protein', 'icon': '🥩'},
      {'title': 'Balanced / Whole Food', 'icon': '🥗'},
      {'title': 'Vegetarian', 'icon': '🥦'},
      {'title': 'Vegan', 'icon': '🌱'},
      {'title': 'Keto / Low Carb', 'icon': '🥑'},
      {'title': 'Pescatarian', 'icon': '🐟'},
    ];

    final allergyOptions = [
      'None',
      'Gluten-Free',
      'Dairy-Free',
      'Nut Allergy',
      'Soy-Free',
      'Egg-Free',
      'Shellfish',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              decoration: _sheetDecoration,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDragHandle(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Nutrition Preferences',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 22),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    'Set diet style, daily meals, water targets & food restrictions',
                    style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DIET TYPE',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: diets.map((d) {
                              final isSel = selectedDiet == d['title'];
                              return ChoiceChip(
                                avatar: Text(d['icon'] as String),
                                label: Text(d['title'] as String),
                                selected: isSel,
                                selectedColor: AppColors.primaryMintLight,
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? AppColors.primaryMintDark : AppColors.textPrimary,
                                ),
                                onSelected: (_) => setState(() => selectedDiet = d['title'] as String),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'DAILY MEAL FREQUENCY',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [3, 4, 5, 6].map((m) {
                              final isSel = selectedMeals == m;
                              return GestureDetector(
                                onTap: () => setState(() => selectedMeals = m),
                                child: Container(
                                  width: 70,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSel ? AppColors.peachLight : const Color(0xFFF3F4F7),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSel ? AppColors.peach : Colors.transparent,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$m',
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: isSel ? AppColors.peach : AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'meals',
                                        style: GoogleFonts.outfit(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: isSel ? AppColors.peach : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'DAILY WATER GOAL',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [2.0, 2.5, 3.0, 3.5, 4.0].map((w) {
                              final isSel = selectedWater == w;
                              return ChoiceChip(
                                label: Text('${w.toStringAsFixed(1)} Litres'),
                                selected: isSel,
                                selectedColor: const Color(0xFFE0F2FE),
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? const Color(0xFF0284C7) : AppColors.textPrimary,
                                ),
                                onSelected: (_) => setState(() => selectedWater = w),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'ALLERGIES & RESTRICTIONS',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: allergyOptions.map((a) {
                              final isSel = selectedAllergies.contains(a);
                              return FilterChip(
                                label: Text(a),
                                selected: isSel,
                                selectedColor: AppColors.coralLight,
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSel ? AppColors.coral : AppColors.textPrimary,
                                ),
                                onSelected: (sel) {
                                  setState(() {
                                    if (a == 'None') {
                                      selectedAllergies = ['None'];
                                    } else {
                                      selectedAllergies.remove('None');
                                      if (sel) {
                                        selectedAllergies.add(a);
                                      } else {
                                        selectedAllergies.remove(a);
                                      }
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMint,
                        foregroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        controller.updateNutritionPreferences(
                          diet: selectedDiet,
                          meals: selectedMeals,
                          water: selectedWater,
                          selectedAllergies: selectedAllergies,
                        );
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Save Nutrition Preferences',
                        style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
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

  // ==========================================
  // 3. WORKOUT PREFERENCES SHEET
  // ==========================================
  static void showWorkoutPreferences(BuildContext context, SettingsController controller) {
    String selectedType = controller.workoutType.value;
    String selectedLevel = controller.experienceLevel.value;
    int selectedDuration = controller.workoutDuration.value;
    int selectedRest = controller.restTime.value;
    String selectedEquip = controller.equipment.value;

    final workoutTypes = [
      {'title': 'Strength & Hypertrophy', 'icon': '🏋️'},
      {'title': 'HIIT & Cardio Blast', 'icon': '⏱️'},
      {'title': 'Calisthenics & Bodyweight', 'icon': '🤸'},
      {'title': 'Yoga & Flexibility', 'icon': '🧘'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              decoration: _sheetDecoration,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDragHandle(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Workout Preferences',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 22),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    'Tailor workout style, difficulty, session length and equipment',
                    style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PREFERRED WORKOUT STYLE',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...workoutTypes.map((t) {
                            final isSel = selectedType == t['title'];
                            return GestureDetector(
                              onTap: () => setState(() => selectedType = t['title'] as String),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSel ? AppColors.blueLight : const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSel ? AppColors.blueAccent : const Color(0xFFEEF0F4),
                                    width: isSel ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(t['icon'] as String, style: const TextStyle(fontSize: 20)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        t['title'] as String,
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: isSel ? AppColors.blueAccent : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (isSel)
                                      const Icon(Icons.check_circle_rounded, color: AppColors.blueAccent, size: 20)
                                    else
                                      const Icon(Icons.circle_outlined, color: Color(0xFFD1D5DB), size: 20),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          Text(
                            'EXPERIENCE LEVEL',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: ['Beginner', 'Intermediate', 'Advanced'].map((lvl) {
                              final isSel = selectedLevel == lvl;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => selectedLevel = lvl),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSel ? AppColors.primaryMintLight : const Color(0xFFF3F4F7),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSel ? AppColors.primaryMint : Colors.transparent,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        lvl,
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isSel ? AppColors.primaryMintDark : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'SESSION DURATION',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [30, 45, 60, 75].map((d) {
                              final isSel = selectedDuration == d;
                              return ChoiceChip(
                                label: Text('$d mins'),
                                selected: isSel,
                                selectedColor: AppColors.primaryMint,
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? AppColors.black : AppColors.textPrimary,
                                ),
                                onSelected: (_) => setState(() => selectedDuration = d),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'REST TIME BETWEEN SETS',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [30, 60, 90, 120].map((r) {
                              final isSel = selectedRest == r;
                              return ChoiceChip(
                                label: Text('$r sec'),
                                selected: isSel,
                                selectedColor: AppColors.peach,
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? AppColors.white : AppColors.textPrimary,
                                ),
                                onSelected: (_) => setState(() => selectedRest = r),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'EQUIPMENT ACCESS',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ['Full Gym', 'Dumbbells Only', 'Bodyweight / Home'].map((eq) {
                              final isSel = selectedEquip == eq;
                              return ChoiceChip(
                                label: Text(eq),
                                selected: isSel,
                                selectedColor: AppColors.lavenderLight,
                                backgroundColor: const Color(0xFFF3F4F7),
                                labelStyle: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? AppColors.lavender : AppColors.textPrimary,
                                ),
                                onSelected: (_) => setState(() => selectedEquip = eq),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMint,
                        foregroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        controller.updateWorkoutPreferences(
                          type: selectedType,
                          level: selectedLevel,
                          duration: selectedDuration,
                          rest: selectedRest,
                          equip: selectedEquip,
                        );
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Save Workout Preferences',
                        style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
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

  // ==========================================
  // 4. APPEARANCE SHEET
  // ==========================================
  static void showAppearance(BuildContext context, SettingsController controller) {
    final modes = [
      {'title': 'System', 'desc': 'Follow system settings', 'icon': Icons.brightness_auto_rounded},
      {'title': 'Light', 'desc': 'Clean and bright aesthetic', 'icon': Icons.light_mode_rounded},
      {'title': 'Dark', 'desc': 'Sleek dark mode, saves battery', 'icon': Icons.dark_mode_rounded},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: _sheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDragHandle(),
              Text(
                'Appearance',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Select your preferred display theme',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ...modes.map((m) {
                return Obx(() {
                  final isSel = controller.appearance.value == m['title'];
                  return GestureDetector(
                    onTap: () {
                      controller.setAppearance(m['title'] as String);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.blueLight : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSel ? AppColors.blueAccent : const Color(0xFFEEF0F4),
                          width: isSel ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(m['icon'] as IconData, color: isSel ? AppColors.blueAccent : AppColors.textSecondary),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m['title'] as String,
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isSel ? AppColors.blueAccent : AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  m['desc'] as String,
                                  style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (isSel)
                            const Icon(Icons.check_circle_rounded, color: AppColors.blueAccent, size: 20),
                        ],
                      ),
                    ),
                  );
                });
              }),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 5. LANGUAGE SHEET
  // ==========================================
  static void showLanguage(BuildContext context, SettingsController controller) {
    final languages = [
      {'name': 'English', 'sub': 'Default (US)', 'flag': '🇺🇸'},
      {'name': 'English (UK)', 'sub': 'British English', 'flag': '🇬🇧'},
      {'name': 'Hindi (हिंदी)', 'sub': 'हिन्दी', 'flag': '🇮🇳'},
      {'name': 'Spanish (Español)', 'sub': 'Español', 'flag': '🇪🇸'},
      {'name': 'French (Français)', 'sub': 'Français', 'flag': '🇫🇷'},
      {'name': 'German (Deutsch)', 'sub': 'Deutsch', 'flag': '🇩🇪'},
      {'name': 'Japanese (日本語)', 'sub': '日本語', 'flag': '🇯🇵'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(22),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          decoration: _sheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDragHandle(),
              Text(
                'Language',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Select your preferred app language',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: languages.length,
                  separatorBuilder: (_, _) => const Divider(color: AppColors.divider, height: 1),
                  itemBuilder: (context, idx) {
                    final item = languages[idx];
                    return Obx(() {
                      final isSel = controller.language.value == item['name'];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        leading: Text(item['flag']!, style: const TextStyle(fontSize: 22)),
                        title: Text(
                          item['name']!,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                            color: isSel ? AppColors.primaryMintDark : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          item['sub']!,
                          style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        trailing: isSel
                            ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryMint, size: 20)
                            : null,
                        onTap: () {
                          controller.setLanguage(item['name']!);
                          Navigator.pop(ctx);
                        },
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 6. UNITS SHEET
  // ==========================================
  static void showUnits(BuildContext context, SettingsController controller) {
    final unitOptions = [
      {
        'title': 'Metric (kg, cm)',
        'desc': 'Weight in kilograms (kg), height in centimeters (cm), distance in km',
        'icon': '📏',
      },
      {
        'title': 'Imperial (lbs, ft)',
        'desc': 'Weight in pounds (lbs), height in feet & inches (ft/in), distance in miles',
        'icon': '📐',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: _sheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDragHandle(),
              Text(
                'Units of Measurement',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose your preferred units for workouts, weight & body stats',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ...unitOptions.map((u) {
                return Obx(() {
                  final isSel = controller.units.value == u['title'];
                  return GestureDetector(
                    onTap: () {
                      controller.setUnits(u['title'] as String);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSel ? const Color(0xFFFEF3C7) : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSel ? const Color(0xFFF59E0B) : const Color(0xFFEEF0F4),
                          width: isSel ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(u['icon'] as String, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u['title'] as String,
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isSel ? const Color(0xFFB45309) : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  u['desc'] as String,
                                  style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (isSel)
                            const Icon(Icons.check_circle_rounded, color: Color(0xFFF59E0B), size: 20),
                        ],
                      ),
                    ),
                  );
                });
              }),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 7. HELP & SUPPORT SHEET
  // ==========================================
  static void showHelpSupport(BuildContext context) {
    final faqs = [
      {
        'q': 'How do I log workouts and track sets?',
        'a': 'Go to the Workouts tab, select any routine, and press "Start Workout". You can log reps, weight, and check off completed sets with automatic rest timers.'
      },
      {
        'q': 'How do I customize my 3D Avatar and goodies?',
        'a': 'Visit the Avatar tab to switch hairstyles, outfits, and fitness accessories. Completing workouts earns Fitto coins to unlock exclusive avatar items in the Shop.'
      },
      {
        'q': 'Can I sync with wearable devices?',
        'a': 'Yes! Fitto integrates with Apple Health, Google Fit, and Bluetooth heart-rate monitors. You can connect your device via Activity > Sync Devices.'
      },
      {
        'q': 'How are daily calories and macro targets calculated?',
        'a': 'Fitto uses your BMR (Basal Metabolic Rate), current weight, activity level, and primary goal (fat loss, maintenance, or muscle gain) to compute customized macros.'
      },
      {
        'q': 'How do I contact customer support?',
        'a': 'You can email support@fitto.health or use our in-app chat. Our fitness coaching and technical team responds within 24 hours.'
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: _sheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDragHandle(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Help & Support',
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                'Frequently asked questions & direct support assistance',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              // Contact options
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        Get.snackbar(
                          'Email Fitto Support',
                          'Opening your mail client to support@fitto.health...',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.primaryMint,
                          colorText: AppColors.black,
                          margin: const EdgeInsets.all(16),
                          borderRadius: 14,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryMintLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.email_outlined, color: AppColors.primaryMintDark, size: 22),
                            const SizedBox(height: 6),
                            Text(
                              'Email Us',
                              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryMintDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        Get.snackbar(
                          'Live Chat Support',
                          'Fitto Support Representative is available Mon-Sat, 9AM-8PM.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.blueAccent,
                          colorText: AppColors.white,
                          margin: const EdgeInsets.all(16),
                          borderRadius: 14,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.blueLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.blueAccent, size: 22),
                            const SizedBox(height: 6),
                            Text(
                              'Live Chat',
                              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blueAccent),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'FREQUENTLY ASKED QUESTIONS',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: faqs.length,
                  itemBuilder: (context, idx) {
                    final item = faqs[idx];
                    return Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEEF0F4)),
                        ),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          title: Text(
                            item['q']!,
                            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          children: [
                            Text(
                              item['a']!,
                              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 8. TERMS & PRIVACY SHEET
  // ==========================================
  static void showTermsPrivacy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DefaultTabController(
          length: 2,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: _sheetDecoration,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDragHandle(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Legal & Privacy',
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 22),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      color: AppColors.primaryMint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    labelColor: AppColors.black,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700),
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    tabs: const [
                      Tab(text: 'Terms of Service'),
                      Tab(text: 'Privacy Policy'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: TabBarView(
                    children: [
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fitto Terms of Service',
                              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Last Updated: October 2026\n\n'
                              '1. Acceptance of Terms\n'
                              'By creating an account or accessing the Fitto application, you agree to comply with and be bound by these Terms of Service. If you do not agree, please do not use the service.\n\n'
                              '2. Health & Medical Disclaimer\n'
                              'Fitto provides fitness and nutritional insights for educational and informational purposes only. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a physician before starting any new training or meal program.\n\n'
                              '3. User Account & Safety\n'
                              'You are responsible for safeguarding your login credentials. You agree to notify us immediately of any unauthorized use of your account.\n\n'
                              '4. Subscriptions & Billing\n'
                              'Premium features and avatar customizations can be purchased as subscriptions or one-time coin bundles through the app store platform.',
                              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fitto Privacy Policy',
                              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Last Updated: October 2026\n\n'
                              '1. Information We Collect\n'
                              'We collect personal details (name, email, age, gender) and health-related metrics (weight, daily steps, logged workouts, meals) to personalize your fitness guidance.\n\n'
                              '2. How We Use Information\n'
                              'Your data is used solely to generate your fitness plans, animate your 3D avatar, and track your streaks. We do NOT sell your personal health data to third-party advertisers.\n\n'
                              '3. Data Encryption & Security\n'
                              'All transmissions between your mobile device and Fitto cloud services are encrypted with TLS 1.3 and stored with AES-256 standards.\n\n'
                              '4. Your Rights\n'
                              'You may request deletion or export of your account data anytime via settings or by contacting privacy@fitto.health.',
                              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F4F7),
                      foregroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: Text('Close', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // 9. ABOUT FITTO SHEET
  // ==========================================
  static void showAboutFitto(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          decoration: _sheetDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDragHandle(),
              const SizedBox(height: 8),
              const FittoLogo(fontSize: 32, showSubtitle: false),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryMintLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Version 1.2.0 • Build 104',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryMintDark,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Your Ultimate Fitness & Wellness Companion',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Personalized training routines, intelligent nutrition logging, and real-time 3D interactive avatar gamification.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEEF0F4)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Release Date', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
                        Text('October 2026', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const Divider(color: AppColors.divider, height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Developed by', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
                        Text('Fitto Health Technologies Inc.', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const Divider(color: AppColors.divider, height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Official Website', style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
                        Text('www.fitto.health', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blueAccent)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMint,
                    foregroundColor: AppColors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.system_update_rounded, size: 18),
                  label: Text('Check for Updates', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Get.snackbar(
                      'Up to Date!',
                      'You are using the latest version of Fitto (v1.2.0).',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.primaryMint,
                      colorText: AppColors.black,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 14,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 10. CONFIRM LOGOUT DIALOG
  // ==========================================
  static void confirmLogout(BuildContext context, SettingsController controller) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Log Out of Fitto?',
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Are you sure you want to log out? Your workout streaks, avatar goodies, and health logs are safely synced.',
            style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                controller.logout();
              },
              child: Text(
                'Log Out',
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }
}
