import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class FittoProgressBar extends StatelessWidget {
  final double percentage; // 0.0 to 1.0
  final double height;
  final Color progressColor;
  final Color backgroundColor;
  final BorderRadius? borderRadius;

  const FittoProgressBar({
    super.key,
    required this.percentage,
    this.height = 8,
    this.progressColor = AppColors.primaryMint,
    this.backgroundColor = const Color(0xFFE5E7EB),
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(height / 2);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: constraints.maxWidth * percentage.clamp(0.0, 1.0),
              height: height,
              decoration: BoxDecoration(
                color: progressColor,
                borderRadius: radius,
              ),
            ),
          );
        },
      ),
    );
  }
}
