import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';
import 'goodie_card.dart';

class RecentUnlocksSection extends StatelessWidget {
  final List<AvatarItemEntity> items;
  final bool Function(String id) isItemEquipped;
  final ValueChanged<AvatarItemEntity> onEquipItem;
  final VoidCallback onSeeAll;

  const RecentUnlocksSection({
    super.key,
    required this.items,
    required this.isItemEquipped,
    required this.onEquipItem,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Unlocks',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: onSeeAll,
              child: Row(
                children: [
                  Text(
                    'See All',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4 items evenly spaced in a row matching reference
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: items.take(4).map((item) {
            final equipped = isItemEquipped(item.id);
            return GoodieCard(
              item: item,
              isEquipped: equipped,
              onEquip: () => onEquipItem(item),
            );
          }).toList(),
        ),
      ],
    );
  }
}
