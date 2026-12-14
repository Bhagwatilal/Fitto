import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';

class MonthlySummaryStat {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const MonthlySummaryStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });
}

class ActivityHistoryController extends GetxController {
  final GetActivityDataUseCase getActivityDataUseCase;
  ActivityHistoryController(this.getActivityDataUseCase);

  final selectedFilter = 'All'.obs;
  final selectedDateTime = DateTime(2026, 9, 27).obs;
  final currentMonth = 'September 2026'.obs;
  final filters = ['All', 'Workouts', 'Nutrition', 'Steps', 'Water'];
  final historyDays = <Map<String, dynamic>>[].obs;

  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  static const List<String> shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  void loadHistory() async {
    try {
      final data = await getActivityDataUseCase.getHistory();
      historyDays.value = data;
    } catch (_) {}
  }

  void selectFilter(String filter) {
    selectedFilter.value = filter;
    // Auto-expand days with matching items
    for (var day in historyDays) {
      if (filter == 'All') {
        day['isExpanded'] = (day['day'] == 27);
      } else {
        final acts = _filterActivities(day['activities'] as List<dynamic>, filter);
        day['isExpanded'] = acts.isNotEmpty;
      }
    }
    historyDays.refresh();
  }

  void previousMonth() {
    final cur = selectedDateTime.value;
    final prev = DateTime(cur.year, cur.month - 1, 1);
    selectedDateTime.value = prev;
    _updateMonthData(prev);
  }

  void nextMonth() {
    final cur = selectedDateTime.value;
    final next = DateTime(cur.year, cur.month + 1, 1);
    selectedDateTime.value = next;
    _updateMonthData(next);
  }

  void selectMonthYear(int year, int month) {
    final newDate = DateTime(year, month, 1);
    selectedDateTime.value = newDate;
    _updateMonthData(newDate);
  }

  void selectDate(DateTime date) {
    selectedDateTime.value = date;
    _updateMonthData(date);
  }

  void _updateMonthData(DateTime date) {
    currentMonth.value = '${monthNames[date.month - 1]} ${date.year}';
    final shortMonth = shortMonthNames[date.month - 1];

    final daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (var i = 0; i < historyDays.length; i++) {
      historyDays[i]['monthYear'] = '$shortMonth ${date.year}';
      final baseDay = (i == 0) ? 27 : 26;
      final actualDay = baseDay > daysInMonth ? (daysInMonth - i) : baseDay;
      historyDays[i]['day'] = actualDay;
      final dayDate = DateTime(date.year, date.month, actualDay);
      historyDays[i]['dayName'] = weekdayNames[dayDate.weekday - 1];
    }
    historyDays.refresh();
  }

  Future<void> openCalendar(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDateTime.value,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2028, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryMint,
              onPrimary: AppColors.black,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      selectDate(picked);
    }
  }

  List<ActivityItemEntity> _filterActivities(List<dynamic> rawActivities, String filter) {
    final list = rawActivities.cast<ActivityItemEntity>();
    switch (filter) {
      case 'Workouts':
        return list.where((a) => a.type == 'workout').toList();
      case 'Nutrition':
        return list.where((a) => a.type == 'meal').toList();
      case 'Steps':
        return list.where((a) => a.type == 'walking').toList();
      case 'Water':
        return list.where((a) => a.type == 'water').toList();
      case 'All':
      default:
        return list;
    }
  }

  List<ActivityItemEntity> getActivitiesForDay(List<dynamic> rawActivities) {
    return _filterActivities(rawActivities, selectedFilter.value);
  }

  void toggleDayExpanded(int index) {
    historyDays[index]['isExpanded'] = !(historyDays[index]['isExpanded'] as bool);
    historyDays.refresh();
  }

  List<MonthlySummaryStat> get monthlySummaryStats {
    final m = selectedDateTime.value.month;
    final y = selectedDateTime.value.year;
    final seed = (y % 10) * 12 + m;

    switch (selectedFilter.value) {
      case 'Workouts':
        final sessions = 14 + (seed % 9);
        final hours = 10 + (seed % 8);
        final mins = (seed * 7) % 55;
        final cals = (4500 + seed * 160).toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
        final consistency = 80 + (seed % 18);
        return [
          MonthlySummaryStat(
            icon: Icons.fitness_center_rounded,
            iconColor: AppColors.primaryMintDark,
            value: '$sessions',
            label: 'Total Sessions',
          ),
          MonthlySummaryStat(
            icon: Icons.access_time_rounded,
            iconColor: AppColors.lavender,
            value: '${hours}h ${mins}m',
            label: 'Training Time',
          ),
          MonthlySummaryStat(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.peach,
            value: cals,
            label: 'Workout kcal',
          ),
          MonthlySummaryStat(
            icon: Icons.bolt_rounded,
            iconColor: AppColors.blueAccent,
            value: '$consistency%',
            label: 'Consistency',
          ),
        ];
      case 'Nutrition':
        final avgCal = (1820 + (seed * 12)).toString();
        final protein = '${130 + (seed % 25)}g';
        final carbs = '${180 + (seed % 30)}g';
        final target = '${85 + (seed % 14)}%';
        return [
          MonthlySummaryStat(
            icon: Icons.restaurant_rounded,
            iconColor: AppColors.peach,
            value: avgCal,
            label: 'Avg Calories',
          ),
          MonthlySummaryStat(
            icon: Icons.egg_alt_rounded,
            iconColor: AppColors.primaryMintDark,
            value: protein,
            label: 'Avg Protein',
          ),
          MonthlySummaryStat(
            icon: Icons.bakery_dining_rounded,
            iconColor: AppColors.lavender,
            value: carbs,
            label: 'Avg Carbs',
          ),
          MonthlySummaryStat(
            icon: Icons.verified_rounded,
            iconColor: AppColors.primaryMint,
            value: target,
            label: 'Target Met',
          ),
        ];
      case 'Steps':
        final stepsNum = 68000 + (seed * 1590);
        final stepsFormatted = stepsNum.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
        final dailyAvg = (stepsNum ~/ 30).toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
        final distance = (stepsNum * 0.00076).toStringAsFixed(1);
        final streak = '${7 + (seed % 12)} Days';
        return [
          MonthlySummaryStat(
            icon: Icons.directions_walk_rounded,
            iconColor: AppColors.blueAccent,
            value: stepsFormatted,
            label: 'Total Steps',
          ),
          MonthlySummaryStat(
            icon: Icons.speed_rounded,
            iconColor: AppColors.primaryMintDark,
            value: dailyAvg,
            label: 'Daily Average',
          ),
          MonthlySummaryStat(
            icon: Icons.map_rounded,
            iconColor: AppColors.lavender,
            value: '$distance km',
            label: 'Total Distance',
          ),
          MonthlySummaryStat(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.coral,
            value: streak,
            label: 'Active Streak',
          ),
        ];
      case 'Water':
        final totalWater = (20.0 + (seed * 0.45)).toStringAsFixed(1);
        final dailyWater = ((20.0 + (seed * 0.45)) / 10).toStringAsFixed(2);
        final metDays = '${7 + (seed % 4)} of 10';
        final rate = '${84 + (seed % 15)}%';
        return [
          MonthlySummaryStat(
            icon: Icons.water_drop_rounded,
            iconColor: const Color(0xFF29B6F6),
            value: '$totalWater L',
            label: 'Total Consumed',
          ),
          MonthlySummaryStat(
            icon: Icons.water_rounded,
            iconColor: const Color(0xFF0288D1),
            value: '$dailyWater L',
            label: 'Daily Average',
          ),
          MonthlySummaryStat(
            icon: Icons.task_alt_rounded,
            iconColor: AppColors.primaryMintDark,
            value: metDays,
            label: 'Goal Met Days',
          ),
          MonthlySummaryStat(
            icon: Icons.favorite_rounded,
            iconColor: AppColors.peach,
            value: rate,
            label: 'Hydration Rate',
          ),
        ];
      case 'All':
      default:
        final burnNum = 11200 + (seed * 135);
        final burnFormatted = burnNum.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
        final workouts = '${14 + (seed % 8)}';
        final stepsNum = 72000 + (seed * 1150);
        final stepsFormatted = stepsNum.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
        final water = '${(21.0 + (seed * 0.38)).toStringAsFixed(1)} L';
        return [
          MonthlySummaryStat(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.coral,
            value: burnFormatted,
            label: 'Calories Burned',
          ),
          MonthlySummaryStat(
            icon: Icons.fitness_center_rounded,
            iconColor: AppColors.primaryMintDark,
            value: workouts,
            label: 'Workouts',
          ),
          MonthlySummaryStat(
            icon: Icons.directions_walk_rounded,
            iconColor: AppColors.blueAccent,
            value: stepsFormatted,
            label: 'Total Steps',
          ),
          MonthlySummaryStat(
            icon: Icons.water_drop_rounded,
            iconColor: const Color(0xFF29B6F6),
            value: water,
            label: 'Water Intake',
          ),
        ];
    }
  }
}
