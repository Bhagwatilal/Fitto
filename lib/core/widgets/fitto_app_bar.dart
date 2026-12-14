import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_assets.dart';
import 'fitto_logo.dart';
import 'fitto_secondary_button.dart';

class FittoAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showLogo;
  final bool showBackButton;
  final VoidCallback? onBackTap;
  final List<Widget>? actions;
  final Color backgroundColor;
  final double elevation;
  final Color? shadowColor;

  const FittoAppBar({
    super.key,
    this.title,
    this.showLogo = false,
    this.showBackButton = true,
    this.onBackTap,
    this.actions,
    this.backgroundColor = Colors.transparent,
    this.elevation = 2.0,
    this.shadowColor,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor =
        (elevation > 0 && backgroundColor == Colors.transparent)
        ? AppColors.white
        : backgroundColor;

    return Container(
      decoration: BoxDecoration(
        color: effectiveBgColor,
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color: (shadowColor ?? Colors.black).withValues(
                    alpha: (0.04 * (elevation / 2)).clamp(0.02, 0.12),
                  ),
                  blurRadius: elevation * 4,
                  offset: Offset(0, elevation),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (showBackButton)
              FittoIconButton(
                size: 40,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
                onPressed: onBackTap ?? () => Get.back(),
              )
            else if (showLogo)
              const FittoLogo(fontSize: 26)
            else
              const SizedBox(width: 40),

            Expanded(
              child: Center(
                child: showLogo && showBackButton
                    ? const FittoLogo(fontSize: 24, showSubtitle: false)
                    : (title != null
                          ? Text(
                              title!,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            )
                          : const SizedBox.shrink()),
              ),
            ),

            if (actions != null && actions!.isNotEmpty)
              Row(mainAxisSize: MainAxisSize.min, children: actions!)
            else
              const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  // Common Header with Notification & Avatar
  static Widget homeHeader({
    required VoidCallback onNotificationTap,
    required VoidCallback onProfileTap,
    int notificationCount = 1,
    double elevation = 2.0,
    Color backgroundColor = AppColors.white,
  }) {
    final headerRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const FittoLogo(fontSize: 28),
        Row(
          children: [
            GestureDetector(
              onTap: onNotificationTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                  if (notificationCount > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.coral,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onProfileTap,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                  boxShadow: AppColors.softCardShadow,
                  image: const DecorationImage(
                    image: AssetImage(AppAssets.userAvatar),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (elevation > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: (0.04 * (elevation / 2)).clamp(0.02, 0.12),
              ),
              blurRadius: elevation * 4,
              offset: Offset(0, elevation),
            ),
          ],
        ),
        child: headerRow,
      );
    }

    return headerRow;
  }

  // Common Shop Header with Cart Badge & Avatar
  static Widget shopHeader({
    required VoidCallback onCartTap,
    required VoidCallback onProfileTap,
    required Widget cartBadge,
    double elevation = 2.0,
    Color backgroundColor = AppColors.white,
  }) {
    final headerRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const FittoLogo(fontSize: 28),
        Row(
          children: [
            GestureDetector(
              onTap: onCartTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                  Positioned(
                    top: -2,
                    right: -2,
                    child: cartBadge,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onProfileTap,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                  boxShadow: AppColors.softCardShadow,
                  image: const DecorationImage(
                    image: AssetImage(AppAssets.userAvatar),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (elevation > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: (0.04 * (elevation / 2)).clamp(0.02, 0.12),
              ),
              blurRadius: elevation * 4,
              offset: Offset(0, elevation),
            ),
          ],
        ),
        child: headerRow,
      );
    }

    return headerRow;
  }
}
