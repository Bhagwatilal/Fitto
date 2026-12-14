import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../routes/app_routes.dart';
import '../../presentation/main/controllers/main_controller.dart';

class FittoBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const FittoBottomNavigation({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  void _handleNavigation(int index) {
    if (onTap != null) {
      onTap!(index);
      return;
    }

    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(index);
      Get.until((route) => route.settings.name == AppRoutes.home || route.isFirst);
      return;
    }

    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Get.offAllNamed(AppRoutes.home);
        break;
      case 1:
        Get.toNamed(AppRoutes.workouts);
        break;
      case 2:
        Get.toNamed(AppRoutes.nutrition);
        break;
      case 3:
        Get.toNamed(AppRoutes.progress);
        break;
      case 4:
        Get.toNamed(AppRoutes.shop);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamically retrieve the system bottom inset (navigation bar or gesture bar)
    final systemBottomPadding = math.max(
      MediaQuery.viewPaddingOf(context).bottom,
      MediaQuery.paddingOf(context).bottom,
    );

    // If device has a 3-button or gesture system navigation bar, add its height plus breathing room;
    // otherwise fallback to a clean standard bottom spacing.
    final effectiveBottomPadding = systemBottomPadding > 0
        ? (systemBottomPadding + 6)
        : 14.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x0C000000),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.only(
          top: 10,
          bottom: effectiveBottomPadding,
          left: 12,
          right: 12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              index: 0,
              label: 'Home',
              icon: Icons.home_rounded,
            ),
            _buildNavItem(
              index: 1,
              label: 'Workouts',
              icon: Icons.fitness_center_rounded,
            ),
            _buildNavItem(
              index: 2,
              label: 'Nutrition',
              icon: Icons.restaurant_rounded,
            ),
            _buildNavItem(
              index: 3,
              label: 'Progress',
              icon: Icons.bar_chart_rounded,
            ),
            _buildNavItem(
              index: 4,
              label: 'Shop',
              icon: Icons.shopping_bag_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isSelected = index == currentIndex;

    return GestureDetector(
      onTap: () => _handleNavigation(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: isSelected
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryMintLight : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primaryMintDark : AppColors.textSecondary,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primaryMintDark : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
