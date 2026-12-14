import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_pill.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../controllers/activity_history_controller.dart';

class _ActivityStyle {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  const _ActivityStyle({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });
}

class ActivityHistoryView extends GetView<ActivityHistoryController> {
  const ActivityHistoryView({super.key});

  _ActivityStyle _getActivityStyle(String type) {
    switch (type) {
      case 'workout':
        return const _ActivityStyle(
          icon: Icons.fitness_center_rounded,
          bgColor: AppColors.primaryMintLight,
          iconColor: AppColors.primaryMintDark,
        );
      case 'meal':
      case 'nutrition':
        return const _ActivityStyle(
          icon: Icons.restaurant_rounded,
          bgColor: AppColors.peachLight,
          iconColor: AppColors.peach,
        );
      case 'walking':
      case 'steps':
        return const _ActivityStyle(
          icon: Icons.directions_walk_rounded,
          bgColor: AppColors.blueLight,
          iconColor: AppColors.blueAccent,
        );
      case 'water':
        return const _ActivityStyle(
          icon: Icons.water_drop_rounded,
          bgColor: Color(0xFFE1F5FE),
          iconColor: Color(0xFF0288D1),
        );
      default:
        return const _ActivityStyle(
          icon: Icons.bolt_rounded,
          bgColor: AppColors.lavenderLight,
          iconColor: AppColors.lavender,
        );
    }
  }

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

              // Top Bar: Back, Fitto Logo + "Activity History", Calendar Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      FittoIconButton(
                        size: 38,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => Get.back(),
                      ),
                      const SizedBox(width: 8),
                      const FittoLogo(fontSize: 22),
                      const SizedBox(width: 6),
                      Text(
                        'Activity History',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => controller.openCalendar(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: AppColors.softCardShadow,
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Filter Pills Row
              SizedBox(
                height: 38,
                child: Obx(
                  () => ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: controller.filters.map((f) {
                      final isSelected = controller.selectedFilter.value == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FittoPill(
                          label: f,
                          isSelected: isSelected,
                          onTap: () => controller.selectFilter(f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Month Selector Header ("September 2026 ⌵" with < and > arrows)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => _showMonthPickerBottomSheet(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      child: Row(
                        children: [
                          Obx(
                            () => Text(
                              controller.currentMonth.value,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      InkWell(
                        onTap: controller.previousMonth,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: const Icon(Icons.chevron_left_rounded, size: 20),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: controller.nextMonth,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: const Icon(Icons.chevron_right_rounded, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Monthly Totals Card (Reactively updates with selected filter!)
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: controller.monthlySummaryStats.map((stat) {
                      return _buildMonthlyTotalItem(
                        icon: stat.icon,
                        iconColor: stat.iconColor,
                        value: stat.value,
                        label: stat.label,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Daily Activity Accordion Cards
              Obx(
                () => ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.historyDays.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = controller.historyDays[index];
                    final isExpanded = item['isExpanded'] as bool;
                    final filteredActivities = controller
                        .getActivitiesForDay(item['activities'] as List<dynamic>);

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppColors.softCardShadow,
                      ),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => controller.toggleDayExpanded(index),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                // Date Column
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item['day']}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${item['dayName']}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${item['monthYear']}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 8,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 14),

                                // Summary Stats
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _buildSmallPillStat(
                                        icon: Icons.local_fire_department_rounded,
                                        iconColor: AppColors.coral,
                                        value: item['calories'] as String,
                                        isHighlighted: controller.selectedFilter.value == 'Nutrition' ||
                                            controller.selectedFilter.value == 'All',
                                      ),
                                      _buildSmallPillStat(
                                        icon: Icons.fitness_center_rounded,
                                        iconColor: AppColors.primaryMintDark,
                                        value: item['activeTime'] as String,
                                        isHighlighted: controller.selectedFilter.value == 'Workouts',
                                      ),
                                      _buildSmallPillStat(
                                        icon: Icons.directions_walk_rounded,
                                        iconColor: AppColors.blueAccent,
                                        value: item['steps'] as String,
                                        isHighlighted: controller.selectedFilter.value == 'Steps',
                                      ),
                                      _buildSmallPillStat(
                                        icon: Icons.water_drop_rounded,
                                        iconColor: const Color(0xFF0288D1),
                                        value: item['water'] as String,
                                        isHighlighted: controller.selectedFilter.value == 'Water',
                                      ),
                                    ],
                                  ),
                                ),

                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),

                          // Expanded Activities List for this Day
                          if (isExpanded) ...[
                            const SizedBox(height: 14),
                            const Divider(color: AppColors.divider),
                            const SizedBox(height: 6),
                            if (filteredActivities.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'No ${controller.selectedFilter.value} logged on this day',
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            else
                              Column(
                                children: filteredActivities.map((act) {
                                  final style = _getActivityStyle(act.type);
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 54,
                                          child: Text(
                                            act.time,
                                            style: GoogleFonts.outfit(
                                              fontSize: 10,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: style.bgColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            style.icon,
                                            size: 15,
                                            color: style.iconColor,
                                          ),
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
                                                  fontSize: 9.5,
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
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 16,
                                          color: AppColors.textSecondary,
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ],
                      ),
                    );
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

  Widget _buildMonthlyTotalItem({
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
          child: Icon(icon, color: iconColor, size: 16),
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
            fontSize: 8,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSmallPillStat({
    required IconData icon,
    required Color iconColor,
    required String value,
    bool isHighlighted = false,
  }) {
    return Container(
      padding: isHighlighted
          ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2)
          : EdgeInsets.zero,
      decoration: isHighlighted
          ? BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(width: 3),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
              color: isHighlighted ? iconColor : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showMonthPickerBottomSheet(BuildContext context) {
    int pickerYear = controller.selectedDateTime.value.year;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Header with year changer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Month',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                setModalState(() {
                                  pickerYear--;
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.pillInactive,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.chevron_left_rounded, size: 20),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                '$pickerYear',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                setModalState(() {
                                  pickerYear++;
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.pillInactive,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.chevron_right_rounded, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Months Grid (4 columns x 3 rows)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 1.8,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: 12,
                      itemBuilder: (context, i) {
                        final monthNum = i + 1;
                        final isSelected =
                            controller.selectedDateTime.value.year == pickerYear &&
                            controller.selectedDateTime.value.month == monthNum;
                        final monthLabel = ActivityHistoryController.shortMonthNames[i];

                        return InkWell(
                          onTap: () {
                            controller.selectMonthYear(pickerYear, monthNum);
                            Navigator.pop(ctx);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryMint
                                  : AppColors.pillInactive,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryMintDark
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              monthLabel,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                fontWeight:
                                    isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.black
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
