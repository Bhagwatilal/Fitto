import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../controllers/avatar_controller.dart';
import '../widgets/avatar_3d_viewer.dart';
import '../widgets/avatar_stats_card.dart';
import '../widgets/goodies_banner.dart';
import '../widgets/recent_unlocks_section.dart';
import '../widgets/transformation_selector.dart';

class AvatarScreen extends GetView<AvatarController> {
  const AvatarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryMint),
            );
          }

          if (controller.isGenderMissing) {
            return _buildGenderCompletionState(context);
          }

          return Stack(
            children: [
              // Scrollable Body Content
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
                      const SizedBox(height: 10),

                      // 2. Main Avatar Hero Area (ONLY the 3D Model & Ground Turntable)
                      _buildMainAvatarSection(),
                      const SizedBox(height: 12),

                      // 3. Horizontal Transformation Pills under the pedestal
                      Center(
                        child: HorizontalTransformationPills(
                          stages: controller.stages,
                          selectedStageId: controller.selectedStageId.value,
                          onSelectStage: controller.selectStage,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 4. Fitness Stats & Progress (Current Level + Streak / Workouts / Active Days)
                      AvatarStatsCard(
                        level: controller.level.value,
                        xp: controller.xp.value,
                        maxXp: controller.maxXp.value,
                        streakDays: controller.streakDays.value,
                        workouts: controller.workoutsCount.value,
                        activeDays: controller.activeDays.value,
                      ),
                      const SizedBox(height: 22),

                      // 5. "Your Transformation" Section Header & Horizontal Stage Cards
                      _buildTransformationSectionHeader(),
                      const SizedBox(height: 12),
                      HorizontalTransformationCards(
                        stages: controller.stages,
                        selectedStageId: controller.selectedStageId.value,
                        onSelectStage: controller.selectStage,
                      ),
                      const SizedBox(height: 22),

                      // 6. "Get Fitto Goodies" Banner
                      GoodiesBanner(
                        onTap: () => Get.toNamed(AppRoutes.fittoLocker),
                      ),
                      const SizedBox(height: 22),

                      // 7. "Recent Unlocks" Section
                      RecentUnlocksSection(
                        items: controller.recentUnlocks,
                        isItemEquipped: controller.isItemEquipped,
                        onEquipItem: controller.equipItem,
                        onSeeAll: () => Get.toNamed(AppRoutes.fittoLocker),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Action Button: "Customize Avatar"
              Positioned(
                left: AppDimensions.paddingScreen,
                right: AppDimensions.paddingScreen,
                bottom: 16,
                child: _buildBottomActionButton(),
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
          onTap: () => Navigator.of(context).canPop() ? Get.back() : Get.offAllNamed(AppRoutes.home),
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

        // Center Title and Subtitle
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Avatar',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Your Fitness Identity',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                  fontSize: 11.5,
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

  Widget _buildMainAvatarSection() {
    return SizedBox(
      height: 390,
      child: Avatar3DViewer(
        isMale: controller.isMale,
        glbModelPath: controller.glbModelPath,
        baseModelImage: controller.baseModelImage,
        equippedTop: controller.equippedTop.value,
        equippedBottom: controller.equippedBottom.value,
        equippedShoes: controller.equippedShoes.value,
        equippedAccessories: controller.equippedAccessories,
        height: 390,
      ),
    );
  }

  Widget _buildTransformationSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Transformation',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              'See your progress over time',
              style: GoogleFonts.outfit(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const Icon(
          Icons.bar_chart_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
      ],
    );
  }

  Widget _buildBottomActionButton() {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.fittoLocker),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.tune_rounded,
              size: 20,
              color: AppColors.black,
            ),
            const SizedBox(width: 8),
            Text(
              'Customize Avatar',
              style: GoogleFonts.outfit(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderCompletionState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.primaryMintLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_add_alt_1_rounded,
                size: 36,
                color: AppColors.primaryMintDark,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Complete Your Profile',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please specify your gender in your Profile to generate your official Fitto 3D Avatar.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => controller.setGenderAndReload('Male'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMint,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text('Male', style: GoogleFonts.outfit(color: AppColors.black, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 14),
                ElevatedButton(
                  onPressed: () => controller.setGenderAndReload('Female'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMint,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text('Female', style: GoogleFonts.outfit(color: AppColors.black, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
