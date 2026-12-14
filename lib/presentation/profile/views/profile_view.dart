import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_section_header.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Top Bar: Back Button, Title, Notification Bell (badge 3), Settings Gear
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      FittoIconButton(
                        size: 40,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Get.back();
                          } else {
                            Get.offAllNamed(AppRoutes.home);
                          }
                        },
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Profile',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          FittoIconButton(
                            size: 38,
                            icon: const Icon(Icons.notifications_none_rounded, size: 20),
                            onPressed: () => Get.toNamed(AppRoutes.notifications),
                          ),
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.coral,
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                '3',
                                style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      FittoIconButton(
                        size: 38,
                        icon: const Icon(Icons.settings_outlined, size: 20),
                        onPressed: controller.openSettings,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 1. User Info Card (Editable on Tap)
              GestureDetector(
                onTap: () => controller.showEditProfileSheet(context),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => controller.showPictureSourceSheet(context),
                        child: Stack(
                          children: [
                            Obx(() {
                              final ImageProvider imgProvider = controller.avatarFile.value != null
                                  ? FileImage(controller.avatarFile.value!)
                                  : AssetImage(controller.avatarPath.value) as ImageProvider;
                              return Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: imgProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            }),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryMint,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 11, color: AppColors.black),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Obx(
                                  () => Text(
                                    controller.userName.value,
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.edit_outlined, size: 14, color: AppColors.primaryMintDark),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Obx(
                              () => Text(
                                controller.userEmail.value,
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Obx(() {
                              final isPlus = controller.isPlusMember.value;
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isPlus ? const Color(0xFFFEF3C7) : AppColors.primaryMintLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('👑', style: TextStyle(fontSize: 10)),
                                    const SizedBox(width: 4),
                                    Text(
                                      isPlus ? 'Fitto Plus Member' : 'Fitto Member',
                                      style: GoogleFonts.outfit(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: isPlus ? const Color(0xFFB45309) : AppColors.primaryMintDark,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 4 Stat Cards Row (Workouts, Meals Logged, Orders, Achievements)
              Row(
                children: [
                  Expanded(
                    child: _buildProfileStat(
                      Icons.local_fire_department_rounded,
                      AppColors.coral,
                      '${controller.workoutsCount.value}',
                      'Workouts',
                      () => Get.toNamed(AppRoutes.workouts),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildProfileStat(
                      Icons.restaurant_rounded,
                      AppColors.primaryMintDark,
                      '${controller.mealsLoggedCount.value}',
                      'Meals Logged',
                      () => Get.toNamed(AppRoutes.mealLog),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildProfileStat(
                      Icons.shopping_cart_outlined,
                      AppColors.blueAccent,
                      '${controller.ordersCount.value}',
                      'Orders',
                      () => Get.toNamed(AppRoutes.cart),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildProfileStat(
                      Icons.star_rounded,
                      const Color(0xFFF59E0B),
                      '${controller.achievementsCount.value}',
                      'Achievements',
                      () => controller.showAllAchievementsSheet(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Your Fitto Avatar Entry Card
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.avatar),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.primaryMint.withValues(alpha: 0.5), width: 1.5),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryMintLight,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Image.asset(
                            AppAssets.avatarHero,
                            width: 38,
                            height: 38,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.accessibility_new_rounded,
                              color: AppColors.primaryMintDark,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Your Fitto Avatar',
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryMintLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '3D',
                                    style: GoogleFonts.outfit(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryMintDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Track your transformation and customize your fitness identity',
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
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 22),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2. "Your Goal" Card (Editable)
              GestureDetector(
                onTap: () => controller.showEditGoalSheet(context),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMintLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primaryMint.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.track_changes_rounded,
                              color: AppColors.primaryMintDark,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Goal',
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Obx(
                                  () => Text(
                                    controller.goalTitle.value,
                                    style: GoogleFonts.outfit(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => controller.showEditGoalSheet(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: AppColors.softCardShadow,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.edit_outlined, size: 12, color: AppColors.primaryMintDark),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Edit Goal',
                                    style: GoogleFonts.outfit(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryMintDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Obx(
                        () => Text(
                          controller.goalSubtitle.value,
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Obx(
                                () => LinearProgressIndicator(
                                  value: controller.goalProgress.value,
                                  minHeight: 7,
                                  backgroundColor: const Color(0xFFC7EFE0),
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryMint),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(
                            () => Text(
                              '${(controller.goalProgress.value * 100).toInt()}%',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 4 Navigation Tiles (2x2)
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildTile(
                        Icons.directions_run_rounded,
                        AppColors.primaryMintLight,
                        AppColors.primaryMintDark,
                        'Workout Plan',
                        'Full Body • ${controller.goalTargetDays.value}',
                        () => controller.onTileTap('Workout Plan'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(
                      () => _buildTile(
                        Icons.apple_rounded,
                        AppColors.coralLight,
                        AppColors.coral,
                        'Nutrition Plan',
                        'High Protein • ${controller.goalDailyCalories.value}',
                        () => controller.onTileTap('Nutrition Plan'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildTile(
                      Icons.sanitizer_outlined,
                      AppColors.primaryMintLight,
                      AppColors.primaryMintDark,
                      'My Orders',
                      'Track your orders',
                      () => controller.onTileTap('My Orders'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildTile(
                      Icons.favorite_rounded,
                      AppColors.coralLight,
                      AppColors.coral,
                      'Health Stats',
                      'Weight • BMI • Progress',
                      () => controller.onTileTap('Health Stats'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 3. "Fitto Plus" Dark Green Hero Banner (Functional Upgrade Flow)
              Obx(() {
                final isPlus = controller.isPlusMember.value;
                return GestureDetector(
                  onTap: () => isPlus
                      ? controller.showManagePlanSheet(context)
                      : controller.showUpgradePlansSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D3325), Color(0xFF0F4734)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: Row(
                      children: [
                        const Text('👑', style: TextStyle(fontSize: 26)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800),
                                  children: [
                                    const TextSpan(text: 'Fitto ', style: TextStyle(color: Colors.white)),
                                    TextSpan(
                                      text: isPlus ? 'Plus Active' : 'Plus',
                                      style: const TextStyle(color: AppColors.primaryMint),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isPlus
                                    ? 'Active Member • Enjoy unlimited AI workouts, macro coaching & 20% discount!'
                                    : 'Unlock premium features, exclusive discounts and personalized plans!',
                                style: GoogleFonts.outfit(
                                  fontSize: 10,
                                  color: const Color(0xFFB1D4C7),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isPlus ? 'Manage Plan' : 'Upgrade Now',
                                style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 3),
                              const Icon(Icons.arrow_forward_rounded, size: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // 4. Recent Activity Section (Clickable View All)
              FittoSectionHeader(
                title: 'Recent Activity',
                actionText: 'View All',
                onActionTap: controller.onRecentActivityViewAll,
              ),
              const SizedBox(height: 6),
              _buildRecentActivityItem(
                Icons.fitness_center_rounded,
                AppColors.primaryMintLight,
                AppColors.primaryMintDark,
                'Workout Completed',
                'Full Body Workout\nToday, 7:30 AM',
                () => Get.toNamed(AppRoutes.workouts),
              ),
              const SizedBox(height: 8),
              _buildRecentActivityItem(
                Icons.ramen_dining_outlined,
                AppColors.peachLight,
                AppColors.peach,
                'Meal Logged',
                'Grilled Chicken Bowl\nToday, 1:15 PM',
                () => Get.toNamed(AppRoutes.mealLog),
              ),
              const SizedBox(height: 8),
              _buildRecentActivityItem(
                Icons.shopping_cart_outlined,
                AppColors.blueLight,
                AppColors.blueAccent,
                'Order Placed',
                'Fitto Whey Protein\nToday, 4:20 PM',
                () => Get.toNamed(AppRoutes.shop),
              ),
              const SizedBox(height: 16),

              // 5. Achievements Section (Clickable View All)
              FittoSectionHeader(
                title: 'Achievements',
                actionText: 'View All',
                onActionTap: () => controller.showAllAchievementsSheet(context),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildAchievementBadge(
                      '10 Workouts',
                      'Keep Going!',
                      AppColors.primaryMintDark,
                      AppColors.primaryMintLight,
                      () => controller.showAllAchievementsSheet(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildAchievementBadge(
                      '7 Day Streak',
                      'Awesome!',
                      AppColors.peach,
                      AppColors.peachLight,
                      () => controller.showAllAchievementsSheet(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildAchievementBadge(
                      'Healthy Eater',
                      'Great Choice!',
                      AppColors.blueAccent,
                      AppColors.blueLight,
                      () => controller.showAllAchievementsSheet(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildAchievementBadge(
                      'Fitto Member',
                      "You're Special!",
                      AppColors.lavender,
                      AppColors.lavenderLight,
                      () => controller.showAllAchievementsSheet(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileStat(IconData icon, Color color, String value, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w800)),
            Text(
              label,
              style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(
    IconData icon,
    Color bg,
    Color iconColor,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700), maxLines: 1),
                  Text(subtitle, style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary), maxLines: 1),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivityItem(
    IconData icon,
    Color bg,
    Color color,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.outfit(fontSize: 10, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementBadge(
    String title,
    String subtitle,
    Color color,
    Color bg,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(Icons.military_tech_rounded, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
            Text(
              subtitle,
              style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
