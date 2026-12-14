import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import 'fitto_progress_bar.dart';

class FittoMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final Widget icon;
  final Color iconBackgroundColor;
  final Color cardBackgroundColor;
  final double? progress;
  final Color? progressColor;
  final VoidCallback? onTap;

  const FittoMetricCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.iconBackgroundColor = AppColors.primaryMintLight,
    this.cardBackgroundColor = AppColors.cardBackground,
    this.progress,
    this.progressColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBackgroundColor,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Center(child: icon),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: 8),
            FittoProgressBar(
              percentage: progress!,
              height: 4,
              progressColor: progressColor ?? AppColors.primaryMint,
            ),
          ],
        ],
      ),
    );
  }
}
