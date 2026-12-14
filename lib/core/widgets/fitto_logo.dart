import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_assets.dart';

class FittoLogo extends StatelessWidget {
  final double fontSize;
  final double? width;
  final double? height;
  final bool showSubtitle;
  final Color? textColor;
  final CrossAxisAlignment alignment;
  final bool isImage;
  final bool isText;
  final BoxFit fit;

  const FittoLogo({
    super.key,
    this.fontSize = 28,
    this.width,
    this.height,
    this.showSubtitle = false,
    this.textColor,
    this.alignment = CrossAxisAlignment.start,
    this.isImage = true,
    this.isText = false,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = textColor ?? AppColors.textPrimary;
    final shouldShowImage = isImage && !isText;

    if (shouldShowImage) {
      final effectiveHeight = height ?? (fontSize * 1.35);
      final effectiveWidth = width ?? (effectiveHeight * 2.0);

      return Image.asset(
        AppAssets.appLogo,
        width: effectiveWidth,
        height: effectiveHeight,
        fit: fit,
        alignment: alignment == CrossAxisAlignment.center
            ? Alignment.center
            : (alignment == CrossAxisAlignment.end
                ? Alignment.centerRight
                : Alignment.centerLeft),
        errorBuilder: (context, error, stackTrace) =>
            _buildTextLogo(effectiveColor),
      );
    }

    return _buildTextLogo(effectiveColor);
  }

  Widget _buildTextLogo(Color effectiveColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'F',
          style: GoogleFonts.outfit(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: effectiveColor,
            letterSpacing: -0.5,
          ),
        ),
        // Custom 'i' with mint green dot and dark stem
        Container(
          margin: EdgeInsets.only(
            left: fontSize * 0.02,
            right: fontSize * 0.03,
            bottom: fontSize * 0.16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: fontSize * 0.22,
                height: fontSize * 0.22,
                decoration: const BoxDecoration(
                  color: AppColors.primaryMint,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(height: fontSize * 0.08),
              Container(
                width: fontSize * 0.17,
                height: fontSize * 0.44,
                decoration: BoxDecoration(
                  color: effectiveColor,
                  borderRadius: BorderRadius.circular(fontSize * 0.04),
                ),
              ),
            ],
          ),
        ),
        Text(
          'tt',
          style: GoogleFonts.outfit(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: effectiveColor,
            letterSpacing: -0.5,
          ),
        ),
        // Custom 'o' with mint circle
        Container(
          margin: EdgeInsets.only(
            left: fontSize * 0.04,
            bottom: fontSize * 0.16,
          ),
          width: fontSize * 0.60,
          height: fontSize * 0.60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryMint,
              width: fontSize * 0.16,
            ),
          ),
        ),
      ],
    );
  }
}
