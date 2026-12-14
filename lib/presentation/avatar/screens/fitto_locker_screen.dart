import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';
import '../controllers/avatar_controller.dart';
import '../widgets/goodie_card.dart';
import '../widgets/locker_category_chip.dart';

class FittoLockerScreen extends GetView<AvatarController> {
  const FittoLockerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Obx(() {
          return Stack(
            children: [
              // Scrollable catalog content
              Positioned.fill(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: AppDimensions.paddingScreen,
                    right: AppDimensions.paddingScreen,
                    top: 10,
                    bottom: 100, // Space for sticky bottom button
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header (Back, Title & Subtitle, Fitto Logo)
                      _buildHeader(context),
                      const SizedBox(height: 14),

                      // 2. Category Chips Bar (ALL, TOPS, BOTTOMS, SHOES, ACCESSORIES)
                      LockerCategoryChips(
                        selectedCategory: controller.selectedCategory.value,
                        onSelectCategory: controller.setCategory,
                      ),
                      const SizedBox(height: 16),

                      // 3. Locker Catalog Items by Section
                      if (controller.selectedCategory.value == AvatarItemCategory.all) ...[
                        _buildLockerSection(
                          category: AvatarItemCategory.tops,
                          title: 'Tops',
                        ),
                        const SizedBox(height: 18),
                        _buildLockerSection(
                          category: AvatarItemCategory.bottoms,
                          title: 'Bottoms',
                        ),
                        const SizedBox(height: 18),
                        _buildLockerSection(
                          category: AvatarItemCategory.shoes,
                          title: 'Shoes',
                        ),
                        const SizedBox(height: 18),
                        _buildLockerSection(
                          category: AvatarItemCategory.accessories,
                          title: 'Accessories',
                        ),
                      ] else ...[
                        _buildSingleCategoryView(controller.selectedCategory.value),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Action Button: "Save Look"
              Positioned(
                left: AppDimensions.paddingScreen,
                right: AppDimensions.paddingScreen,
                bottom: 16,
                child: _buildSaveLookButton(),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Back button
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              size: 26,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Center Title & Subtitle
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Fitto Locker',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Outfits, Accessories & More',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Fitto Brand Logo
        const FittoLogo(
          height: 28,
          alignment: CrossAxisAlignment.end,
        ),
      ],
    );
  }

  Widget _buildLockerSection({
    required AvatarItemCategory category,
    required String title,
  }) {
    final items = controller.lockerItems.where((i) => i.category == category).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header with See All
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () => controller.setCategory(category),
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
        // 4 items row matching reference
        items.length <= 4
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: items.map((item) {
                  final isEquipped = controller.isItemEquipped(item.id);
                  return GoodieCard(
                    item: item,
                    isEquipped: isEquipped,
                    onEquip: () => controller.equipItem(item),
                  );
                }).toList(),
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: items.map((item) {
                    final isEquipped = controller.isItemEquipped(item.id);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GoodieCard(
                        item: item,
                        isEquipped: isEquipped,
                        onEquip: () => controller.equipItem(item),
                      ),
                    );
                  }).toList(),
                ),
              ),
      ],
    );
  }

  Widget _buildSingleCategoryView(AvatarItemCategory category) {
    final items = controller.lockerItems.where((i) => i.category == category).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              category.sectionTitle,
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${items.length} items',
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            final isEquipped = controller.isItemEquipped(item.id);
            return GoodieCard(
              item: item,
              isEquipped: isEquipped,
              onEquip: () => controller.equipItem(item),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSaveLookButton() {
    return GestureDetector(
      onTap: controller.isSaving.value ? null : controller.saveLook,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.primaryMint,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryMint.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: controller.isSaving.value
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: AppColors.black,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 19,
                      color: AppColors.black,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Save Look',
                      style: GoogleFonts.outfit(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
