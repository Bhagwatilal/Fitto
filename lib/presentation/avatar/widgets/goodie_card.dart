import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';

class GoodieCard extends StatelessWidget {
  final AvatarItemEntity item;
  final bool isEquipped;
  final VoidCallback? onEquip;
  final VoidCallback? onTap;
  final double? width;

  const GoodieCard({
    super.key,
    required this.item,
    required this.isEquipped,
    this.onEquip,
    this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Fit exactly 4 cards across the available width (screen - 32 padding - 24 spacing)
    final autoWidth = ((screenWidth - 32 - 24) / 4).clamp(74.0, 90.0);
    final cardWidth = width ?? autoWidth;

    return GestureDetector(
      onTap: item.isLocked ? null : (onEquip ?? onTap),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: cardWidth,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        decoration: BoxDecoration(
          color: isEquipped
              ? AppColors.primaryMintLight.withValues(alpha: 0.5)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEquipped
                ? AppColors.primaryMint
                : const Color(0xFFF1F5F9),
            width: isEquipped ? 1.6 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isEquipped
                  ? AppColors.primaryMint.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image area
            SizedBox(
              height: 58,
              child: Center(
                child: Image.asset(
                  item.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.checkroom_rounded,
                    size: 28,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),

            // Item Title
            Text(
              item.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),

            // Bottom action / status
            if (item.isLocked)
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2F6),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.lock_rounded,
                  size: 11,
                  color: Color(0xFF94A3B8),
                ),
              )
            else if (isEquipped)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryMintLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 10,
                      color: AppColors.primaryMintDark,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'Equipped',
                      style: GoogleFonts.outfit(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryMintDark,
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9), // Soft pill background
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Equip',
                  style: GoogleFonts.outfit(
                    fontSize: 9.0,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
