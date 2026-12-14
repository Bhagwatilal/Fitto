import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../../../core/widgets/fitto_search_bar.dart';
import '../../../core/widgets/fitto_pill.dart';
import '../controllers/workouts_controller.dart';

class WorkoutsView extends GetView<WorkoutsController> {
  final bool isEmbedded;
  const WorkoutsView({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: isEmbedded
          ? null
          : const FittoBottomNavigation(currentIndex: 1),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingScreen,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Top Bar: Fitto Logo on left, Search bar + filter button
              const FittoLogo(fontSize: 26),
              const SizedBox(height: 12),

              // Search Bar with Filter Button
              Obx(
                () => FittoSearchBar(
                  hintText: 'Search workouts...',
                  onChanged: (val) => controller.searchQuery.value = val,
                  onFilterTap: () => _showFilterBottomSheet(context),
                  trailingIcon: controller.hasActiveFilters
                      ? Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.tune_rounded,
                              color: AppColors.primaryMintDark,
                              size: 20,
                            ),
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.peach,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // Title: "Workouts", "Choose a category and start your journey."
              Text(
                'Workouts',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose a category and start your journey.',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),

              // Category Pills
              SizedBox(
                height: 38,
                child: Obx(
                  () => ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: controller.categories.map((cat) {
                      final isSelected =
                          controller.selectedCategory.value == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FittoPill(
                          label: cat,
                          isSelected: isSelected,
                          onTap: () => controller.selectCategory(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2-Column Grid of Workout Categories
              Obx(() {
                final cards = controller.filteredCategoryCards;
                if (cards.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No workouts found',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try adjusting your search or filters.',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: controller.resetFilters,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryMintLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Reset Filters',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryMintDark,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 400 / 255,
                  ),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final item = cards[index];
                    return _buildCategoryGridCard(item);
                  },
                );
              }),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E5EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Workouts',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.resetFilters();
                    },
                    child: Text(
                      'Reset All',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.peach,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Category Section
              Text(
                'Category',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.categories.map((cat) {
                    final isSel = controller.selectedCategory.value == cat;
                    return FittoPill(
                      label: cat,
                      isSelected: isSel,
                      onTap: () => controller.selectCategory(cat),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Difficulty Section
              Text(
                'Difficulty',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.difficulties.map((diff) {
                    final isSel = controller.selectedDifficulty.value == diff;
                    return FittoPill(
                      label: diff,
                      isSelected: isSel,
                      onTap: () => controller.selectDifficulty(diff),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Duration Section
              Text(
                'Duration',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.durations.map((dur) {
                    final isSel = controller.selectedDuration.value == dur;
                    return FittoPill(
                      label: dur,
                      isSelected: isSel,
                      onTap: () => controller.selectDuration(dur),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Apply Filters CTA
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryGridCard(WorkoutCategoryItem item) {
    return GestureDetector(
      onTap: () => controller.onSelectCard(item),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Image.asset(item.imageAsset, fit: BoxFit.fill),
        ),
      ),
    );
  }
}
