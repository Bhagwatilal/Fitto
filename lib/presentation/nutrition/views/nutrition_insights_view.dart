import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_pill.dart';
import '../controllers/nutrition_controller.dart';

class NutritionInsightsView extends GetView<NutritionController> {
  const NutritionInsightsView({super.key});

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

              // Top Bar: Back button, Title, Settings / Info Action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                    onPressed: () => Get.back(),
                  ),
                  Text(
                    'Nutrition Insights',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textPrimary),
                    onPressed: () => _showEditGoalSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Timeframe Filter Pills (Today, This Week, This Month)
              SizedBox(
                height: 38,
                child: Obx(
                  () => ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: controller.insightTimeframes.map((tf) {
                      final isSelected = controller.selectedInsightTimeframe.value == tf;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FittoPill(
                          label: tf,
                          isSelected: isSelected,
                          onTap: () => controller.selectedInsightTimeframe.value = tf,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Hero Calorie Balance Card
              _buildHeroCalorieCard(context),
              const SizedBox(height: 16),

              // Weekly Calorie Intake Bar Chart Card
              _buildWeeklyChartCard(),
              const SizedBox(height: 16),

              // Macro Distribution Breakdown Card
              _buildMacroDistributionCard(),
              const SizedBox(height: 16),

              // Meal Category Distribution Card
              _buildMealCategoryBreakdownCard(),
              const SizedBox(height: 16),

              // Smart Nutrition Coach Recommendations
              _buildCoachRecommendationsCard(),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCalorieCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Obx(() {
        final consumed = controller.timeframeCaloriesConsumed;
        final goal = controller.timeframeCalorieGoal;
        final remaining = controller.timeframeCaloriesRemaining;
        final progress = controller.timeframeCalorieProgress;
        final remPercent = controller.timeframeRemainingPercent;
        final title = controller.timeframeBudgetTitle;
        final goalLabel = controller.timeframeGoalLabel;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryMintLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.insights_rounded, color: AppColors.primaryMintDark, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showEditGoalSheet(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.edit_outlined, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            'Edit Goal',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 3 Stat Boxes
            Row(
              children: [
                Expanded(
                  child: _buildStatColumn(
                    label: goalLabel,
                    value: '$goal',
                    unit: 'kcal',
                    color: AppColors.primaryMintDark,
                    bg: AppColors.primaryMintLight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatColumn(
                    label: 'Consumed',
                    value: '$consumed',
                    unit: 'kcal',
                    color: AppColors.coral,
                    bg: AppColors.coralLight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatColumn(
                    label: 'Remaining',
                    value: '$remaining',
                    unit: 'kcal ($remPercent%)',
                    color: AppColors.blueAccent,
                    bg: AppColors.blueLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryMint),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toInt()}% completed',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryMintDark,
                  ),
                ),
                Text(
                  '$remPercent% budget remaining',
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatColumn({
    required String label,
    required String value,
    required String unit,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            unit,
            style: GoogleFonts.outfit(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Obx(() {
        final title = controller.timeframeChartTitle;
        final subtitle = controller.timeframeChartSubtitle;
        final bars = controller.timeframeChartBars;

        // Calculate maximum value to scale bar heights dynamically
        int maxCal = 1;
        for (var b in bars) {
          final c = (b['cals'] as int?) ?? 0;
          if (c > maxCal) maxCal = c;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  subtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryMintDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Dynamic Bars (Daily Schedule, 7 Days, or 4 Weeks)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: bars.map((item) {
                final label = item['label'] as String;
                final cals = (item['cals'] as int?) ?? 0;
                final isHighlight = (item['isHighlight'] as bool?) ?? false;
                final ratio = (cals / (maxCal > 0 ? maxCal : 1)).clamp(0.08, 1.0);

                return Column(
                  children: [
                    Text(
                      cals > 0 ? '$cals' : '0',
                      style: GoogleFonts.outfit(
                        fontSize: 9,
                        fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
                        color: isHighlight ? AppColors.primaryMintDark : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 24,
                      height: 90 * ratio,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isHighlight
                              ? [AppColors.primaryMint, AppColors.primaryMintDark]
                              : [const Color(0xFFCBD5E1), const Color(0xFF94A3B8)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w500,
                        color: isHighlight ? AppColors.primaryMintDark : AppColors.textSecondary,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMacroDistributionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Obx(() {
        final carbs = controller.timeframeCarbsConsumed;
        final carbsGoal = controller.timeframeCarbsGoal;
        final protein = controller.timeframeProteinConsumed;
        final proteinGoal = controller.timeframeProteinGoal;
        final fats = controller.timeframeFatsConsumed;
        final fatsGoal = controller.timeframeFatsGoal;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Macro Distribution',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            _buildMacroBarRow(
              label: 'Carbohydrates',
              consumed: carbs,
              goal: carbsGoal,
              color: AppColors.primaryMint,
              icon: Icons.eco_rounded,
            ),
            const SizedBox(height: 14),

            _buildMacroBarRow(
              label: 'Protein',
              consumed: protein,
              goal: proteinGoal,
              color: const Color(0xFFE879A8),
              icon: Icons.fitness_center_rounded,
            ),
            const SizedBox(height: 14),

            _buildMacroBarRow(
              label: 'Healthy Fats',
              consumed: fats,
              goal: fatsGoal,
              color: AppColors.peach,
              icon: Icons.water_drop_rounded,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMacroBarRow({
    required String label,
    required int consumed,
    required int goal,
    required Color color,
    required IconData icon,
  }) {
    final progress = (consumed / (goal > 0 ? goal : 1)).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Text(
              '${consumed}g / ${goal}g',
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildMealCategoryBreakdownCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Obx(() {
        final breakdown = controller.timeframeMealBreakdown;
        final total = controller.timeframeCaloriesConsumed > 0 ? controller.timeframeCaloriesConsumed : 1;
        final bk = breakdown['Breakfast'] ?? 0;
        final ln = breakdown['Lunch'] ?? 0;
        final dn = breakdown['Dinner'] ?? 0;
        final sn = breakdown['Snacks'] ?? 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meal Calorie Breakdown',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildMealBreakdownPill('Breakfast', bk, total, AppColors.peach)),
                const SizedBox(width: 8),
                Expanded(child: _buildMealBreakdownPill('Lunch', ln, total, AppColors.yellowAccent)),
                const SizedBox(width: 8),
                Expanded(child: _buildMealBreakdownPill('Dinner', dn, total, AppColors.lavender)),
                const SizedBox(width: 8),
                Expanded(child: _buildMealBreakdownPill('Snacks', sn, total, AppColors.coral)),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMealBreakdownPill(String title, int cals, int total, Color color) {
    final pct = ((cals / total) * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$cals',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '$pct%',
            style: GoogleFonts.outfit(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachRecommendationsCard() {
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
        final tips = controller.timeframeCoachTips;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryMint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome, color: AppColors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Text(
                  'Fitto Nutrition Coach Tips',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...tips.map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  tip,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1E293B),
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  void _showEditGoalSheet(BuildContext context) {
    int currentGoal = controller.calorieGoal.value > 0 ? controller.calorieGoal.value : 2000;
    final textController = TextEditingController(text: '$currentGoal');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void updateGoal(int val) {
              final clamped = val.clamp(800, 6000);
              setSheetState(() {
                currentGoal = clamped;
                textController.text = '$clamped';
              });
            }

            final calculatedCarbs = (currentGoal * 0.50 / 4).round();
            final calculatedProtein = (currentGoal * 0.25 / 4).round();
            final calculatedFats = (currentGoal * 0.25 / 9).round();

            final presets = [1600, 1800, 2000, 2200, 2500];

            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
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
                    // Sheet Handle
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
                    const SizedBox(height: 18),

                    // Header Row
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
                              child: const Icon(
                                Icons.edit_calendar_rounded,
                                color: AppColors.primaryMintDark,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daily Calorie Budget',
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Customize your daily target',
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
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
                    const SizedBox(height: 20),

                    // Big Stepper Display
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Minus 100 button
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => updateGoal(currentGoal - 100),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: const Icon(Icons.remove_rounded, color: AppColors.textPrimary),
                              ),
                            ),
                          ),

                          // Target Value Display
                          Column(
                            children: [
                              Text(
                                '$currentGoal',
                                style: GoogleFonts.outfit(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryMintDark,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'kcal / day',
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),

                          // Plus 100 button
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => updateGoal(currentGoal + 100),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: const Icon(Icons.add_rounded, color: AppColors.textPrimary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Quick Preset Chips
                    Text(
                      'Quick Presets',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: presets.map((preset) {
                          final isSelected = currentGoal == preset;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Material(
                              color: isSelected ? AppColors.primaryMint : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => updateGoal(preset),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primaryMint : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Text(
                                    '$preset kcal',
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      color: isSelected ? AppColors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Custom Calorie Input
                    Text(
                      'Or enter exact calories',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: textController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      onChanged: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed != null && parsed > 0) {
                          setSheetState(() {
                            currentGoal = parsed;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter calories (e.g. 2150)',
                        hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary),
                        suffixText: 'kcal',
                        suffixStyle: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryMintDark,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.primaryMint, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Projected Macro Breakdown Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryMint.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.pie_chart_rounded, size: 16, color: AppColors.primaryMintDark),
                              const SizedBox(width: 6),
                              Text(
                                'Recommended Macro Target Split',
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryMintDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildMacroPreviewPill('Carbs (50%)', '${calculatedCarbs}g', AppColors.primaryMintDark),
                              _buildMacroPreviewPill('Protein (25%)', '${calculatedProtein}g', const Color(0xFFE879A8)),
                              _buildMacroPreviewPill('Fats (25%)', '${calculatedFats}g', AppColors.peach),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Action Buttons (Cancel / Save Goal)
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryMint,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              final parsed = int.tryParse(textController.text.trim()) ?? currentGoal;
                              if (parsed > 0) {
                                controller.updateCalorieGoal(parsed);
                                Navigator.of(sheetContext).pop();
                              }
                            },
                            child: Text(
                              'Save Daily Goal',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMacroPreviewPill(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
