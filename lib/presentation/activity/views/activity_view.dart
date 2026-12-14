import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_circular_progress.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../controllers/activity_controller.dart';

class ActivityView extends GetView<ActivityController> {
  const ActivityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: const FittoBottomNavigation(currentIndex: 3),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Top Bar: Back, Fitto Logo + "Activity Tracking", Calendar Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                    onPressed: () => Get.back(),
                  ),
                  const Column(
                    children: [
                      FittoLogo(fontSize: 22, showSubtitle: false),
                      Text(
                        'Activity Tracking',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.calendar_month_outlined, size: 20, color: AppColors.textPrimary),
                    onPressed: controller.openHistory,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Weekly Overview Header + "This Week ⌵"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Weekly Overview',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'This Week',
                          style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 7 Days Horizontal Selector (Responsive Expanded)
              Obx(
                () => Row(
                  children: controller.weekDays.map((item) {
                    final isSelected = controller.selectedDay.value == item['day'];
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => controller.selectDay(item['day'] as int),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryMint : AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: Column(
                            children: [
                              Text(
                                item['name'] as String,
                                style: GoogleFonts.outfit(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? AppColors.white : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item['day']}',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? AppColors.white : AppColors.textPrimary,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(height: 2),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // 4 Stat Cards Row
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.local_fire_department_rounded,
                      iconBg: AppColors.coralLight,
                      iconColor: AppColors.coral,
                      value: '420 kcal',
                      label: 'Calories Burned',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.directions_run_rounded,
                      iconBg: AppColors.primaryMintLight,
                      iconColor: AppColors.primaryMintDark,
                      value: '1h 20m',
                      label: 'Active Time',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.directions_walk_rounded,
                      iconBg: AppColors.blueLight,
                      iconColor: AppColors.blueAccent,
                      value: '8,450',
                      label: 'Steps',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.track_changes_rounded,
                      iconBg: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFF59E0B),
                      value: '3/4',
                      label: 'Goals Completed',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Hourly Calories Burned Chart Card
              Container(
                padding: const EdgeInsets.all(16),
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Calories Burned',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        // Toggle Pills (Calories, Steps, Time)
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            color: AppColors.inputBackground,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: ['Calories', 'Steps', 'Time'].map((m) {
                              final isSel = m == 'Calories';
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                                decoration: BoxDecoration(
                                  color: isSel ? AppColors.primaryMint : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  m,
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                    color: isSel ? AppColors.white : AppColors.textSecondary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '420 kcal',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_upward_rounded, color: AppColors.primaryMint, size: 14),
                        Text(
                          '+12% vs. yesterday',
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryMint,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Hourly Bar Chart
                    SizedBox(
                      height: 110,
                      child: Row(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('400', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                              Text('300', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                              Text('200', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                              Text('100', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                              Text('0', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildBar(0.12),
                                _buildBar(0.08),
                                _buildBar(0.15),
                                _buildBar(0.15),
                                _buildBar(0.15),
                                _buildBar(0.35),
                                _buildBar(0.42),
                                _buildBar(0.30),
                                _buildBar(0.40),
                                _buildBar(0.50),
                                _buildBar(0.40),
                                _buildBar(0.25),
                                _buildBar(0.35),
                                _buildBar(0.60),
                                _buildBar(0.68),
                                _buildBar(0.95), // 6 PM Peak
                                _buildBar(0.52),
                                _buildBar(0.55),
                                _buildBar(0.30),
                                _buildBar(0.24),
                                _buildBar(0.18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text('6 AM', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                          Text('9 AM', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                          Text('12 PM', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                          Text('3 PM', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                          Text('6 PM', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                          Text('9 PM', style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4 Circular Progress Meters (Workout, Nutrition, Water, Steps)
              Row(
                children: [
                  Expanded(
                    child: _buildRingMetric(
                      title: 'Workout',
                      icon: Icons.directions_run_rounded,
                      iconColor: AppColors.primaryMint,
                      value: '1h 20m',
                      subvalue: 'of 1h 30m',
                      percentage: 0.88,
                      ringColor: AppColors.primaryMint,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildRingMetric(
                      title: 'Nutrition',
                      icon: Icons.restaurant_rounded,
                      iconColor: AppColors.peach,
                      value: '1,650',
                      subvalue: 'of 2,000 kcal',
                      percentage: 0.82,
                      ringColor: AppColors.peach,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildRingMetric(
                      title: 'Water',
                      icon: Icons.water_drop_rounded,
                      iconColor: AppColors.blueAccent,
                      value: '1.8 L',
                      subvalue: 'of 2.5 L',
                      percentage: 0.72,
                      ringColor: AppColors.blueAccent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildRingMetric(
                      title: 'Steps',
                      icon: Icons.directions_walk_rounded,
                      iconColor: AppColors.lavender,
                      value: '8,450',
                      subvalue: 'of 10,000',
                      percentage: 0.84,
                      ringColor: AppColors.lavender,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Today's Activities Timeline Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Activities",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primaryMintLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.add_rounded, size: 14, color: AppColors.primaryMintDark),
                          const SizedBox(width: 4),
                          Text(
                            'Add Activity',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryMintDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Activities Timeline List
              Obx(
                () => ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.activities.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final act = controller.activities[index];
                    return _buildTimelineItem(act);
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 8,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double fraction) {
    return Container(
      width: 7,
      height: 70 * fraction,
      decoration: BoxDecoration(
        color: AppColors.primaryMint,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildRingMetric({
    required String title,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String subvalue,
    required double percentage,
    required Color ringColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        children: [
          FittoCircularProgress(
            percentage: percentage,
            size: 44,
            strokeWidth: 4.5,
            progressColor: ringColor,
            centerWidget: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subvalue,
              style: GoogleFonts.outfit(
                fontSize: 7.5,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w600),
              ),
              const Icon(Icons.chevron_right_rounded, size: 10),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(dynamic act) {
    Color iconColor;
    Color iconBg;
    IconData iconData;

    switch (act.type) {
      case 'workout':
        iconColor = AppColors.primaryMintDark;
        iconBg = AppColors.primaryMintLight;
        iconData = Icons.fitness_center_rounded;
        break;
      case 'meal':
        iconColor = AppColors.peach;
        iconBg = AppColors.peachLight;
        iconData = Icons.restaurant_rounded;
        break;
      case 'water':
        iconColor = AppColors.blueAccent;
        iconBg = AppColors.blueLight;
        iconData = Icons.water_drop_rounded;
        break;
      default:
        iconColor = AppColors.lavender;
        iconBg = AppColors.lavenderLight;
        iconData = Icons.directions_walk_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Row(
        children: [
          Text(
            act.time,
            style: GoogleFonts.outfit(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: iconColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, color: iconColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  act.title,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  act.subtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            act.valueText,
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
