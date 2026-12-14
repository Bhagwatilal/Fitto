import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_bottom_sheets.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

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

              // Top Bar: Back, Fitto Logo + "Settings"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                    onPressed: () => Get.back(),
                  ),
                  const Column(
                    children: [
                      FittoLogo(fontSize: 22, showSubtitle: false),
                      Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 18),

              // Group: Goals & Preferences
              _buildSectionTitle('Goals & Preferences'),
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    Obx(
                      () => _buildSettingsRow(
                        icon: Icons.track_changes_rounded,
                        iconBg: AppColors.primaryMintLight,
                        iconColor: AppColors.primaryMintDark,
                        title: 'Fitness Goals',
                        subtitle: '${controller.targetDays.value} days/wk • ${controller.dailyCalories.value} kcal',
                        trailingText: controller.fitnessGoal.value,
                        onTap: () => SettingsBottomSheets.showFitnessGoals(context, controller),
                      ),
                    ),
                    _buildDivider(),
                    Obx(
                      () => _buildSettingsRow(
                        icon: Icons.restaurant_rounded,
                        iconBg: AppColors.peachLight,
                        iconColor: AppColors.peach,
                        title: 'Nutrition Preferences',
                        subtitle: '${controller.mealsPerDay.value} meals/day • ${controller.waterTargetLiters.value}L water',
                        trailingText: controller.dietType.value,
                        onTap: () => SettingsBottomSheets.showNutritionPreferences(context, controller),
                      ),
                    ),
                    _buildDivider(),
                    Obx(
                      () => _buildSettingsRow(
                        icon: Icons.fitness_center_rounded,
                        iconBg: AppColors.blueLight,
                        iconColor: AppColors.blueAccent,
                        title: 'Workout Preferences',
                        subtitle: controller.workoutType.value,
                        trailingText: '${controller.workoutDuration.value} mins',
                        onTap: () => SettingsBottomSheets.showWorkoutPreferences(context, controller),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Group: Notifications
              _buildSectionTitle('Notifications'),
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    Obx(
                      () => _buildSwitchRow(
                        icon: Icons.notifications_none_rounded,
                        iconBg: AppColors.coralLight,
                        iconColor: AppColors.coral,
                        title: 'Notifications',
                        subtitle: 'Workout reminders, meal alerts and more',
                        value: controller.notificationsEnabled.value,
                        onChanged: controller.toggleNotifications,
                      ),
                    ),
                    _buildDivider(),
                    Obx(
                      () => _buildSwitchRow(
                        icon: Icons.mail_outline_rounded,
                        iconBg: AppColors.lavenderLight,
                        iconColor: AppColors.lavender,
                        title: 'Marketing Updates',
                        subtitle: 'Offers, new products and tips',
                        value: controller.marketingUpdatesEnabled.value,
                        onChanged: controller.toggleMarketing,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Group: App Settings
              _buildSectionTitle('App Settings'),
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    Obx(
                      () => _buildSettingsRow(
                        icon: Icons.dark_mode_outlined,
                        iconBg: AppColors.blueLight,
                        iconColor: AppColors.blueAccent,
                        title: 'Appearance',
                        subtitle: 'Light mode, Dark mode, or System',
                        trailingText: controller.appearance.value,
                        onTap: () => SettingsBottomSheets.showAppearance(context, controller),
                      ),
                    ),
                    _buildDivider(),
                    Obx(
                      () => _buildSettingsRow(
                        icon: Icons.language_rounded,
                        iconBg: AppColors.primaryMintLight,
                        iconColor: AppColors.primaryMintDark,
                        title: 'Language',
                        subtitle: 'Choose your preferred language',
                        trailingText: controller.language.value,
                        onTap: () => SettingsBottomSheets.showLanguage(context, controller),
                      ),
                    ),
                    _buildDivider(),
                    Obx(
                      () => _buildSettingsRow(
                        icon: Icons.straighten_rounded,
                        iconBg: const Color(0xFFFEF3C7),
                        iconColor: const Color(0xFFF59E0B),
                        title: 'Units',
                        subtitle: 'kg / lbs, cm / ft, km / miles',
                        trailingText: controller.units.value,
                        onTap: () => SettingsBottomSheets.showUnits(context, controller),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Group: Support
              _buildSectionTitle('Support'),
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    _buildSettingsRow(
                      icon: Icons.help_outline_rounded,
                      iconBg: AppColors.primaryMintLight,
                      iconColor: AppColors.primaryMintDark,
                      title: 'Help & Support',
                      subtitle: 'FAQs, email support, live chat',
                      onTap: () => SettingsBottomSheets.showHelpSupport(context),
                    ),
                    _buildDivider(),
                    _buildSettingsRow(
                      icon: Icons.article_outlined,
                      iconBg: AppColors.blueLight,
                      iconColor: AppColors.blueAccent,
                      title: 'Terms & Privacy',
                      subtitle: 'Terms of service & privacy policy',
                      onTap: () => SettingsBottomSheets.showTermsPrivacy(context),
                    ),
                    _buildDivider(),
                    _buildSettingsRow(
                      icon: Icons.info_outline_rounded,
                      iconBg: AppColors.coralLight,
                      iconColor: AppColors.coral,
                      title: 'About Fitto',
                      subtitle: 'Version 1.2.0 • Build 104',
                      onTap: () => SettingsBottomSheets.showAboutFitto(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Log Out Button
              GestureDetector(
                onTap: () => SettingsBottomSheets.confirmLogout(context, controller),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.coralLight,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.logout_rounded, color: AppColors.coral, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Log Out',
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.coral,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softCardShadow,
      );

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? trailingText,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (trailingText != null) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    trailingText,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryMintDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: AppColors.primaryMint,
            activeThumbColor: AppColors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 62, right: 14),
      child: Divider(color: AppColors.divider, height: 1),
    );
  }
}
