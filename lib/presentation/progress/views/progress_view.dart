import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../../../core/widgets/fitto_pill.dart';
import '../../../core/widgets/fitto_section_header.dart';
import '../controllers/progress_controller.dart';

class ProgressView extends GetView<ProgressController> {
  final bool isEmbedded;
  const ProgressView({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: isEmbedded ? null : const FittoBottomNavigation(currentIndex: 3),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Top Bar: Logo + Interactive Dropdown "This Week ⌵"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const FittoLogo(fontSize: 26),
                  Obx(
                    () => PopupMenuButton<String>(
                      initialValue: controller.selectedTimeframe.value,
                      onSelected: (val) => controller.selectTimeframe(val),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      color: AppColors.white,
                      itemBuilder: (context) {
                        return controller.timeframes.map((tf) {
                          final isSelected = tf == controller.selectedTimeframe.value;
                          return PopupMenuItem<String>(
                            value: tf,
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 18,
                                  color: isSelected
                                      ? AppColors.primaryMint
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  tf,
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight:
                                        isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppColors.softCardShadow,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              controller.selectedTimeframe.value,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.textPrimary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter Tabs (Overview, Workouts, Nutrition, Activity)
              // Wrapped in SingleChildScrollView to completely prevent horizontal overflow
              Obx(
                () => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  clipBehavior: Clip.none,
                  child: Row(
                    children: controller.tabs.map((tab) {
                      final isSelected = controller.selectedTab.value == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FittoPill(
                          label: tab,
                          isSelected: isSelected,
                          onTap: () => controller.selectTab(tab),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Content Switcher for selected tab: stays right on this screen!
              Obx(() {
                switch (controller.selectedTab.value) {
                  case 'Workouts':
                    return _buildWorkoutsTab(context);
                  case 'Nutrition':
                    return _buildNutritionTab(context);
                  case 'Activity':
                    return _buildActivityTab(context);
                  case 'Overview':
                  default:
                    return _buildOverviewTab(context);
                }
              }),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // 1. OVERVIEW TAB
  // ==========================================
  Widget _buildOverviewTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Card: "Your Progress"
        GestureDetector(
          onTap: controller.onProgressHeroTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 155,
            decoration: BoxDecoration(
              color: AppColors.darkCharcoal,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Clean Athlete Image on right
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 190,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(26),
                      bottomRight: Radius.circular(26),
                    ),
                    child: Image.asset(
                      AppAssets.workoutDetailsHero,
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                ),
                // Gradient overlay to fade to dark
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.darkCharcoal,
                          AppColors.darkCharcoal.withValues(alpha: 0.90),
                          AppColors.darkCharcoal.withValues(alpha: 0.20),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.48, 0.72, 1.0],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                ),
                // Text & Progress
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Your Progress',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 175,
                        child: Text(
                          controller.progressSubtitle.value,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: const Color(0xFFBAC0CF),
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          SizedBox(
                            width: 130,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: controller.progressFraction.value,
                                minHeight: 8,
                                backgroundColor: const Color(0xFF32363F),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.primaryMint),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            controller.progressPercentageText.value,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Interactive Circular Arrow Action Button
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.darkCharcoal,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 4 Stat Cards Row (Steps, Calories, Active Time, Workouts)
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                icon: Icons.directions_walk_rounded,
                iconBg: AppColors.primaryMintLight,
                iconColor: AppColors.primaryMintDark,
                label: 'Steps',
                value: controller.stepsDisplay.value,
                target: controller.stepsTargetDisplay.value,
                progress: controller.stepsFraction.value,
                progressColor: AppColors.primaryMint,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.local_fire_department_rounded,
                iconBg: AppColors.peachLight,
                iconColor: AppColors.peach,
                label: 'Calories',
                value: controller.caloriesDisplay.value,
                target: controller.caloriesTargetDisplay.value,
                progress: controller.caloriesFraction.value,
                progressColor: AppColors.peach,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.access_time_rounded,
                iconBg: AppColors.lavenderLight,
                iconColor: AppColors.lavender,
                label: 'Active Time',
                value: controller.activeTimeDisplay.value,
                target: controller.activeTimeTargetDisplay.value,
                progress: controller.activeTimeFraction.value,
                progressColor: AppColors.lavender,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.fitness_center_rounded,
                iconBg: AppColors.blueLight,
                iconColor: AppColors.blueAccent,
                label: 'Workouts',
                value: controller.workoutsDisplay.value,
                target: controller.workoutsTargetDisplay.value,
                progress: controller.workoutsFraction.value,
                progressColor: AppColors.blueAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Steps Bar Chart Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primaryMintLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.directions_walk_rounded,
                          color: AppColors.primaryMintDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Steps Trend',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.outfit(fontSize: 16),
                      children: [
                        TextSpan(
                          text: '${controller.stepsDisplay.value} ',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: controller.stepsTargetDisplay.value,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Custom Steps Chart
              SizedBox(
                height: 130,
                child: Row(
                  children: [
                    // Y-Axis labels
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('12K',
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: AppColors.textSecondary)),
                        Text('8K',
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: AppColors.textSecondary)),
                        Text('4K',
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: AppColors.textSecondary)),
                        Text('0',
                            style: GoogleFonts.outfit(
                                fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(width: 8),

                    // Bars
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildChartBar('Mon', 0.58, AppColors.primaryMint),
                          _buildChartBar('Tue', 0.82, AppColors.primaryMint),
                          _buildChartBar('Wed', 0.82, AppColors.primaryMint),
                          _buildChartBar('Thu', 0.52, AppColors.primaryMint),
                          _buildChartBar('Fri', 1.0, AppColors.primaryMint),
                          _buildChartBar('Sat', 0.50, AppColors.primaryMint),
                          _buildChartBar('Sun', 0.65, const Color(0xFFE2E6EC)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Side-by-side mini charts (Calories Burned & Active Time)
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppColors.softCardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.peachLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.peach,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Calories Burned',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${controller.caloriesDisplay.value} ',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: controller.caloriesTargetDisplay.value,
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildMiniBar('Mon', 0.6, AppColors.peach),
                        _buildMiniBar('Tue', 0.7, AppColors.peach),
                        _buildMiniBar('Wed', 0.8, AppColors.peach),
                        _buildMiniBar('Thu', 0.4, const Color(0xFFFFE0D1)),
                        _buildMiniBar('Fri', 0.75, AppColors.peach),
                        _buildMiniBar('Sat', 0.9, const Color(0xFFFFE0D1)),
                        _buildMiniBar('Sun', 0.45, const Color(0xFFE2E6EC)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppColors.softCardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.lavenderLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.access_time_rounded,
                            color: AppColors.lavender,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active Time',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${controller.activeTimeDisplay.value} ',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: controller.activeTimeTargetDisplay.value,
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildMiniBar('Mon', 0.6, AppColors.lavender),
                        _buildMiniBar('Tue', 0.9, AppColors.lavender),
                        _buildMiniBar('Wed', 0.5, const Color(0xFFE2D6F6)),
                        _buildMiniBar('Thu', 0.35, AppColors.lavender),
                        _buildMiniBar('Fri', 0.95, AppColors.lavender),
                        _buildMiniBar('Sat', 0.5, const Color(0xFFE2D6F6)),
                        _buildMiniBar('Sun', 0.4, const Color(0xFFE2E6EC)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Workout Summary Section
        FittoSectionHeader(
          title: 'Workout Summary',
          actionText: 'See All',
          onActionTap: () => controller.selectTab('Workouts'),
        ),
        const SizedBox(height: 8),

        // Summary Item Card
        GestureDetector(
          onTap: controller.onWorkoutSummaryTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppColors.softCardShadow,
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 60,
                    height: 52,
                    child: Image.asset(
                      AppAssets.workoutDetailsHero,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Full Body Workout',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '30 mins',
                            style: GoogleFonts.outfit(
                                fontSize: 11, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.local_fire_department_rounded,
                              size: 12, color: AppColors.peach),
                          const SizedBox(width: 4),
                          Text(
                            '320 kcal',
                            style: GoogleFonts.outfit(
                                fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Mon, 22 Sep',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 2. WORKOUTS TAB
  // ==========================================
  Widget _buildWorkoutsTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Workouts Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkCharcoal,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Workout Performance',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${controller.workoutSessionsDone.value} of 5 weekly sessions complete',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: const Color(0xFFBAC0CF),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryMint.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${(controller.workoutConsistencyFraction.value * 100).toInt()}% Done',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryMint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: controller.workoutConsistencyFraction.value,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF32363F),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primaryMint),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildHeroMiniStat(
                    label: 'Active Duration',
                    value: controller.workoutMinutesTotal.value,
                    icon: Icons.timer_outlined,
                  ),
                  _buildHeroMiniStat(
                    label: 'Total Burn',
                    value: controller.workoutCaloriesBurned.value,
                    icon: Icons.local_fire_department_rounded,
                  ),
                  _buildHeroMiniStat(
                    label: 'Intensity Score',
                    value: '8.4 / 10',
                    icon: Icons.bolt_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Stat Cards for Workouts
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                icon: Icons.fitness_center_rounded,
                iconBg: AppColors.blueLight,
                iconColor: AppColors.blueAccent,
                label: 'Sessions',
                value: controller.workoutSessionsDone.value,
                target: controller.workoutSessionsTarget.value,
                progress: controller.workoutConsistencyFraction.value,
                progressColor: AppColors.blueAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.sports_gymnastics_rounded,
                iconBg: AppColors.primaryMintLight,
                iconColor: AppColors.primaryMintDark,
                label: 'Strength',
                value: '3',
                target: '120 mins',
                progress: 0.75,
                progressColor: AppColors.primaryMint,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.directions_run_rounded,
                iconBg: AppColors.peachLight,
                iconColor: AppColors.peach,
                label: 'Cardio',
                value: '1',
                target: '35 mins',
                progress: 0.50,
                progressColor: AppColors.peach,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.self_improvement_rounded,
                iconBg: AppColors.lavenderLight,
                iconColor: AppColors.lavender,
                label: 'Mobility',
                value: '1',
                target: '30 mins',
                progress: 0.60,
                progressColor: AppColors.lavender,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Workout Frequency & Intensity Chart
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Weekly Training Frequency',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Target: 5 days',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 120,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildTrainingBar('Mon', '45m', 0.9, AppColors.primaryMint),
                    _buildTrainingBar('Tue', '30m', 0.6, AppColors.peach),
                    _buildTrainingBar('Wed', 'Rest', 0.1, const Color(0xFFE2E6EC)),
                    _buildTrainingBar('Thu', '50m', 1.0, AppColors.primaryMint),
                    _buildTrainingBar('Fri', '40m', 0.8, AppColors.lavender),
                    _buildTrainingBar('Sat', 'Rest', 0.1, const Color(0xFFE2E6EC)),
                    _buildTrainingBar('Sun', '20m', 0.4, AppColors.blueAccent),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Muscle Group Focus Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Muscle Focus Breakdown',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              _buildFocusBar('Upper Body (Chest, Shoulders, Arms)', 0.45, '45%', AppColors.primaryMint),
              const SizedBox(height: 10),
              _buildFocusBar('Lower Body (Quads, Glutes, Calves)', 0.30, '30%', AppColors.blueAccent),
              const SizedBox(height: 10),
              _buildFocusBar('Core & Abs', 0.15, '15%', AppColors.peach),
              const SizedBox(height: 10),
              _buildFocusBar('Cardio Endurance', 0.10, '10%', AppColors.lavender),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recent Completed Sessions
        FittoSectionHeader(
          title: 'Recent Sessions',
          actionText: 'Browse More',
          onActionTap: () => Get.toNamed(AppRoutes.workouts),
        ),
        const SizedBox(height: 8),
        _buildWorkoutSessionCard(
          title: 'Full Body Strength & Hypertrophy',
          category: 'Strength Training',
          duration: '45 mins',
          calories: '380 kcal',
          date: 'Today, 08:30 AM',
          image: AppAssets.catStrength,
          onTap: controller.onWorkoutSummaryTap,
        ),
        const SizedBox(height: 10),
        _buildWorkoutSessionCard(
          title: 'High Intensity Calorie Shred',
          category: 'HIIT Cardio',
          duration: '30 mins',
          calories: '310 kcal',
          date: 'Yesterday, 06:15 PM',
          image: AppAssets.catHiit,
          onTap: controller.onWorkoutSummaryTap,
        ),
        const SizedBox(height: 10),
        _buildWorkoutSessionCard(
          title: 'Spine & Hip Mobility Recovery',
          category: 'Mobility & Stretch',
          duration: '20 mins',
          calories: '95 kcal',
          date: 'Sun, 21 Sep',
          image: AppAssets.catYoga,
          onTap: controller.onWorkoutSummaryTap,
        ),
      ],
    );
  }

  // ==========================================
  // 3. NUTRITION TAB
  // ==========================================
  Widget _buildNutritionTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nutrition Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkCharcoal,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nutrition & Diet Adherence',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Daily Average: ${controller.nutritionCaloriesAvg.value} kcal',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: const Color(0xFFBAC0CF),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.peach.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '92% on Target',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.peach,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 0.92,
                  minHeight: 8,
                  backgroundColor: Color(0xFF32363F),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.peach),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildHeroMiniStat(
                    label: 'Target Budget',
                    value: '2,100 kcal',
                    icon: Icons.flag_rounded,
                  ),
                  _buildHeroMiniStat(
                    label: 'Net Deficit',
                    value: '-320 kcal',
                    icon: Icons.trending_down_rounded,
                  ),
                  _buildHeroMiniStat(
                    label: 'Streak',
                    value: '6 Days',
                    icon: Icons.local_fire_department_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Macro Stat Cards
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                icon: Icons.restaurant_menu_rounded,
                iconBg: AppColors.peachLight,
                iconColor: AppColors.peach,
                label: 'Avg Calories',
                value: controller.nutritionCaloriesAvg.value,
                target: controller.nutritionCaloriesTarget.value,
                progress: 0.92,
                progressColor: AppColors.peach,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.egg_alt_rounded,
                iconBg: AppColors.primaryMintLight,
                iconColor: AppColors.primaryMintDark,
                label: 'Protein',
                value: '${controller.proteinGrams.value}g',
                target: '/ ${controller.proteinTarget}g',
                progress: controller.proteinGrams.value / controller.proteinTarget,
                progressColor: AppColors.primaryMint,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.bakery_dining_rounded,
                iconBg: AppColors.lavenderLight,
                iconColor: AppColors.lavender,
                label: 'Carbs',
                value: '${controller.carbsGrams.value}g',
                target: '/ ${controller.carbsTarget}g',
                progress: controller.carbsGrams.value / controller.carbsTarget,
                progressColor: AppColors.lavender,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.opacity_rounded,
                iconBg: AppColors.blueLight,
                iconColor: AppColors.blueAccent,
                label: 'Fats',
                value: '${controller.fatGrams.value}g',
                target: '/ ${controller.fatTarget}g',
                progress: controller.fatGrams.value / controller.fatTarget,
                progressColor: AppColors.blueAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Interactive Hydration Tracker Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.blueLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.water_drop_rounded,
                          color: AppColors.blueAccent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hydration Tracker',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Daily Goal: 3,000 ml',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Obx(
                    () => Text(
                      '${controller.waterIntakeMl.value} ml',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blueAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(
                () => ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (controller.waterIntakeMl.value / controller.waterTargetMl)
                        .clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: AppColors.blueLight,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.blueAccent),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => controller.addWater(250),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: Text('+250 ml',
                          style: GoogleFonts.outfit(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.blueAccent,
                        side: const BorderSide(color: AppColors.blueAccent),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.addWater(500),
                      icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                      label: Text('+500 ml',
                          style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blueAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Calorie Trend vs Burn Chart
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weekly Calorie Intake Trend',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Target baseline: 2,100 kcal / day',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 120,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildNutritionBar('Mon', '1,920', 0.90, AppColors.peach),
                    _buildNutritionBar('Tue', '2,050', 0.96, AppColors.peach),
                    _buildNutritionBar('Wed', '1,880', 0.88, AppColors.peach),
                    _buildNutritionBar('Thu', '2,150', 1.00, AppColors.peach),
                    _buildNutritionBar('Fri', '1,950', 0.92, AppColors.peach),
                    _buildNutritionBar('Sat', '2,200', 1.02, const Color(0xFFFF9565)),
                    _buildNutritionBar('Sun', '1,910', 0.90, AppColors.peach),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Link to Nutrition Log & Recipes
        FittoSectionHeader(
          title: 'Diet Actions',
          actionText: 'Open Nutrition',
          onActionTap: () => Get.toNamed(AppRoutes.nutrition),
        ),
      ],
    );
  }

  // ==========================================
  // 4. ACTIVITY TAB
  // ==========================================
  Widget _buildActivityTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Activity Rings Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkCharcoal,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Movement & Rings',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Move • Exercise • Stand goals on track',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: const Color(0xFFBAC0CF),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryMint.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '88% Closed',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryMint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _buildActivityRingBar(
                  'Move (Active Calories)', '480 / 600 kcal', 0.80, AppColors.peach),
              const SizedBox(height: 10),
              _buildActivityRingBar(
                  'Exercise (Minutes)', '45 / 60 mins', 0.75, AppColors.primaryMint),
              const SizedBox(height: 10),
              _buildActivityRingBar(
                  'Stand (Hours)', '11 / 12 hrs', 0.92, AppColors.blueAccent),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Activity Stats Cards
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                icon: Icons.map_rounded,
                iconBg: AppColors.blueLight,
                iconColor: AppColors.blueAccent,
                label: 'Distance',
                value: controller.distanceKm.value,
                target: controller.distanceTarget.value,
                progress: 0.85,
                progressColor: AppColors.blueAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.local_fire_department_rounded,
                iconBg: AppColors.peachLight,
                iconColor: AppColors.peach,
                label: 'Active Burn',
                value: controller.activeBurnKcal.value,
                target: controller.activeBurnTarget.value,
                progress: 0.80,
                progressColor: AppColors.peach,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.favorite_rounded,
                iconBg: const Color(0xFFFFE8E8),
                iconColor: const Color(0xFFFF4B4B),
                label: 'Heart Rate',
                value: '${controller.avgHeartRate.value} bpm',
                target: 'Resting avg',
                progress: 0.72,
                progressColor: const Color(0xFFFF4B4B),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                icon: Icons.stairs_rounded,
                iconBg: AppColors.lavenderLight,
                iconColor: AppColors.lavender,
                label: 'Floors',
                value: controller.floorsClimbed.value,
                target: '/ 15 floors',
                progress: 0.93,
                progressColor: AppColors.lavender,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Hourly Movement Distribution
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hourly Movement Distribution',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Peak activity recorded during morning session (8-10 AM)',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 110,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildActivityHourBar('6 AM', 0.25, AppColors.primaryMint),
                    _buildActivityHourBar('8 AM', 0.95, AppColors.primaryMint),
                    _buildActivityHourBar('10 AM', 0.70, AppColors.primaryMint),
                    _buildActivityHourBar('12 PM', 0.40, AppColors.primaryMint),
                    _buildActivityHourBar('2 PM', 0.35, AppColors.primaryMint),
                    _buildActivityHourBar('4 PM', 0.50, AppColors.primaryMint),
                    _buildActivityHourBar('6 PM', 0.80, AppColors.primaryMint),
                    _buildActivityHourBar('8 PM', 0.30, const Color(0xFFE2E6EC)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Heart Rate Zones Breakdown Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Heart Rate Intensity Zones',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              _buildHRZoneRow('Zone 1: Warm Up & Recovery (< 115 bpm)', '45 mins', 0.40,
                  AppColors.primaryMint),
              const SizedBox(height: 10),
              _buildHRZoneRow('Zone 2: Fat Burn (115 - 135 bpm)', '38 mins', 0.35,
                  AppColors.blueAccent),
              const SizedBox(height: 10),
              _buildHRZoneRow('Zone 3: Cardio Aerobic (135 - 155 bpm)', '22 mins', 0.20,
                  AppColors.peach),
              const SizedBox(height: 10),
              _buildHRZoneRow('Zone 4: Peak Anaerobic (> 155 bpm)', '8 mins', 0.08,
                  const Color(0xFFFF4B4B)),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HELPER WIDGETS
  // ==========================================

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    required String target,
    required double progress,
    required Color progressColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: iconBg.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            target,
            style: GoogleFonts.outfit(
              fontSize: 8,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 3.5,
              backgroundColor: Colors.black.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMiniStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryMint, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 10,
                color: const Color(0xFFBAC0CF),
              ),
            ),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChartBar(String day, double heightFraction, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 16,
          height: 90 * heightFraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: GoogleFonts.outfit(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniBar(String day, double heightFraction, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 8,
          height: 45 * heightFraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          day,
          style: GoogleFonts.outfit(
            fontSize: 8,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTrainingBar(
      String day, String duration, double heightFraction, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          duration,
          style: GoogleFonts.outfit(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 18,
          height: 75 * heightFraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: GoogleFonts.outfit(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionBar(
      String day, String kcal, double heightFraction, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          kcal,
          style: GoogleFonts.outfit(
            fontSize: 8,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 16,
          height: 75 * heightFraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: GoogleFonts.outfit(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityHourBar(
      String time, double heightFraction, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 14,
          height: 70 * heightFraction,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          time,
          style: GoogleFonts.outfit(
            fontSize: 9,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFocusBar(
      String label, double fraction, String percentText, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              percentText,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: const Color(0xFFF0F2F5),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityRingBar(
      String label, String value, double fraction, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: const Color(0xFF32363F),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildHRZoneRow(
      String label, String duration, double fraction, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              duration,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 5,
            backgroundColor: const Color(0xFFF0F2F5),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutSessionCard({
    required String title,
    required String category,
    required String duration,
    required String calories,
    required String date,
    required String image,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 60,
                height: 52,
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        duration,
                        style: GoogleFonts.outfit(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.local_fire_department_rounded,
                          size: 12, color: AppColors.peach),
                      const SizedBox(width: 4),
                      Text(
                        calories,
                        style: GoogleFonts.outfit(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  date,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
