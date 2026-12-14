import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

class FittoSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final Widget? icon;
  final bool isFullWidth;
  final double height;
  final double borderRadius;

  const FittoSecondaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor = AppColors.pillInactive,
    this.textColor = AppColors.textPrimary,
    this.borderColor,
    this.icon,
    this.isFullWidth = false,
    this.height = AppDimensions.buttonHeightSmall,
    this.borderRadius = AppDimensions.radiusPill,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: 1.2)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FittoIconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final double size;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  const FittoIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.backgroundColor = AppColors.white,
    this.size = 48.0,
    this.border,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: border,
        boxShadow: boxShadow ?? AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(size / 2),
          onTap: onPressed,
          child: Center(child: icon),
        ),
      ),
    );
  }
}
