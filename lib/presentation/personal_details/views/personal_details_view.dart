import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../core/widgets/fitto_primary_button.dart';
import '../controllers/personal_details_controller.dart';

class PersonalDetailsView extends GetView<PersonalDetailsController> {
  const PersonalDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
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
              // Top Bar: Back, 4-segment progress bar, Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [const FittoLogo(fontSize: 22, showSubtitle: true)],
              ),
              const SizedBox(height: 16),

              // Title and illustration
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tell Us About Yourself',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.outfit(
                                fontSize: 29,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Your Personal\n',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Details',
                                  style: TextStyle(
                                    color: AppColors.primaryMint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'This helps us create a personalized plan for your goals.',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 125,
                    height: 145,
                    child: Image.asset(
                      AppAssets.personalDetailsArt,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Gender Section
              Text(
                'Gender',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: _buildGenderCard(
                        title: 'Male',
                        icon: Icons.male_rounded,
                        isSelected: controller.selectedGender.value == 'Male',
                        onTap: () => controller.setGender('Male'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildGenderCard(
                        title: 'Female',
                        icon: Icons.female_rounded,
                        isSelected: controller.selectedGender.value == 'Female',
                        onTap: () => controller.setGender('Female'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildGenderCard(
                        title: 'Other',
                        icon: Icons.person_outline_rounded,
                        isSelected: controller.selectedGender.value == 'Other',
                        onTap: () => controller.setGender('Other'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Age & Height Row
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildSelectorCard(
                        icon: Icons.calendar_today_rounded,
                        iconBg: AppColors.lavenderLight,
                        iconColor: AppColors.lavender,
                        label: 'Age',
                        value: '${controller.age.value}',
                        options: controller.ageOptions
                            .map((e) => '$e')
                            .toList(),
                        onChanged: (val) =>
                            controller.age.value = int.parse(val),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => _buildSelectorCard(
                        icon: Icons.height_rounded,
                        iconBg: AppColors.primaryMintLight,
                        iconColor: AppColors.primaryMintDark,
                        label: 'Height',
                        value: '${controller.heightCm.value} cm',
                        options: controller.heightOptions
                            .map((e) => '$e cm')
                            .toList(),
                        onChanged: (val) => controller.heightCm.value =
                            int.parse(val.replaceAll(' cm', '')),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Weight & Activity Level Row
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildSelectorCard(
                        icon: Icons.scale_rounded,
                        iconBg: AppColors.peachLight,
                        iconColor: AppColors.peach,
                        label: 'Weight',
                        value: '${controller.weightKg.value} kg',
                        options: controller.weightOptions
                            .map((e) => '$e kg')
                            .toList(),
                        onChanged: (val) => controller.weightKg.value =
                            int.parse(val.replaceAll(' kg', '')),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => _buildSelectorCard(
                        icon: Icons.directions_run_rounded,
                        iconBg: AppColors.lavenderLight,
                        iconColor: AppColors.lavender,
                        label: 'Activity Level',
                        value: controller.activityLevel.value,
                        options: controller.activityLevels,
                        onChanged: (val) =>
                            controller.activityLevel.value = val,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Fitness Experience Container
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: AppColors.softCardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.primaryMintLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.fitness_center_rounded,
                            color: AppColors.primaryMintDark,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Fitness Experience',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Obx(
                      () => Row(
                        children: controller.experiences.map((exp) {
                          final isSelected =
                              controller.fitnessExperience.value == exp;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => controller.setExperience(exp),
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryMintLight
                                      : AppColors.inputBackground,
                                  borderRadius: BorderRadius.circular(20),
                                  border: isSelected
                                      ? Border.all(
                                          color: AppColors.primaryMint,
                                          width: 1.2,
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      exp,
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.textPrimary
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.black
                                              : const Color(0xFFBDC2D1),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 6,
                                                height: 6,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: AppColors.black,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: AppColors.scaffoldBackground,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingScreen,
              8,
              AppDimensions.paddingScreen,
              16,
            ),
            child: Row(
              children: [
                FittoIconButton(
                  size: 50,
                  backgroundColor: AppColors.white,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () => Get.back(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FittoPrimaryButton(
                    text: 'Next',
                    height: 50,
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.white,
                      size: 18,
                    ),
                    onPressed: controller.onNext,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 96,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryMintLight : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: AppColors.primaryMint, width: 1.5)
              : null,
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.black
                          : const Color(0xFFCBD0DE),
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.black,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
            Icon(
              icon,
              size: 26,
              color: isSelected
                  ? AppColors.primaryMintDark
                  : AppColors.textPrimary,
            ),
            const Spacer(),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.inputBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                items: options.map((opt) {
                  return DropdownMenuItem<String>(value: opt, child: Text(opt));
                }).toList(),
                onChanged: (newVal) {
                  if (newVal != null) onChanged(newVal);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
