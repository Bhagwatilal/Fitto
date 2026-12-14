import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';
import '../../home/controllers/home_controller.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class AchievementItem {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final bool isUnlocked;
  final String? unlockedDate;
  final int currentProgress;
  final int totalRequired;

  const AchievementItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    this.isUnlocked = true,
    this.unlockedDate,
    this.currentProgress = 1,
    this.totalRequired = 1,
  });
}

class SubscriptionPlan {
  final String id;
  final String title;
  final String duration;
  final String price;
  final String? originalPrice;
  final String billingPeriod;
  final String? badge;
  final bool isPopular;

  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.duration,
    required this.price,
    this.originalPrice,
    required this.billingPeriod,
    this.badge,
    this.isPopular = false,
  });
}

class ProfileController extends GetxController {
  final GetUserProfileUseCase getUserProfileUseCase;
  ProfileController(this.getUserProfileUseCase);

  final user = Rxn<UserEntity>();

  // Profile fields (Reactive)
  final userName = 'Bhagwatilal Joshi'.obs;
  final userEmail = 'bhagwatilal.joshi@gmail.com'.obs;
  final userPhone = '+91 98765 43210'.obs;
  final userGender = 'Male'.obs;
  final userAge = 26.obs;
  final userHeight = 178.obs; // cm
  final userWeight = 72.5.obs; // kg
  final avatarPath = AppAssets.userAvatar.obs;
  final avatarFile = Rxn<File>();
  final _picker = ImagePicker();
  final userRole = 'Fitto Member'.obs;
  final isPlusMember = false.obs;
  final activePlan = ''.obs;

  // Goal fields (Reactive)
  final goalTitle = 'Build a Healthier You'.obs;
  final goalSubtitle = 'Stay consistent and keep going!'.obs;
  final goalProgress = 0.70.obs;
  final goalTargetDays = '4 days/week'.obs;
  final goalDailyCalories = '2,000 kcal'.obs;

  // Stats
  final workoutsCount = 42.obs;
  final mealsLoggedCount = 126.obs;
  final ordersCount = 18.obs;
  final achievementsCount = 12.obs;

  // Upgrade Plan selection
  final selectedPlanIndex = 0.obs;
  final isUpgrading = false.obs;

  final List<SubscriptionPlan> subscriptionPlans = const [
    SubscriptionPlan(
      id: 'plan_annual',
      title: 'Annual Plan',
      duration: '12 Months',
      price: '₹1,999',
      originalPrice: '₹3,588',
      billingPeriod: 'Billed annually (₹166/month)',
      badge: 'SAVE 45% • BEST VALUE',
      isPopular: true,
    ),
    SubscriptionPlan(
      id: 'plan_monthly',
      title: 'Monthly Plan',
      duration: '1 Month',
      price: '₹299',
      billingPeriod: 'Billed monthly, cancel anytime',
    ),
    SubscriptionPlan(
      id: 'plan_lifetime',
      title: 'Lifetime VIP',
      duration: 'Forever',
      price: '₹4,999',
      originalPrice: '₹9,999',
      billingPeriod: 'One-time payment, lifetime perks',
      badge: 'VIP FOUNDER',
    ),
  ];

  final List<AchievementItem> allAchievements = const [
    AchievementItem(
      id: 'ach_1',
      title: '10 Workouts',
      subtitle: 'Keep Going!',
      description: 'Completed your first 10 fitness training workouts.',
      icon: Icons.fitness_center_rounded,
      iconColor: AppColors.primaryMintDark,
      bgColor: AppColors.primaryMintLight,
      isUnlocked: true,
      unlockedDate: 'Unlocked 12 days ago',
      currentProgress: 10,
      totalRequired: 10,
    ),
    AchievementItem(
      id: 'ach_2',
      title: '7 Day Streak',
      subtitle: 'Awesome!',
      description: 'Logged your activity for 7 consecutive days.',
      icon: Icons.local_fire_department_rounded,
      iconColor: AppColors.peach,
      bgColor: AppColors.peachLight,
      isUnlocked: true,
      unlockedDate: 'Unlocked 3 days ago',
      currentProgress: 7,
      totalRequired: 7,
    ),
    AchievementItem(
      id: 'ach_3',
      title: 'Healthy Eater',
      subtitle: 'Great Choice!',
      description: 'Hit daily protein and macro targets for 14 straight days.',
      icon: Icons.restaurant_rounded,
      iconColor: AppColors.blueAccent,
      bgColor: AppColors.blueLight,
      isUnlocked: true,
      unlockedDate: 'Unlocked 1 week ago',
      currentProgress: 14,
      totalRequired: 14,
    ),
    AchievementItem(
      id: 'ach_4',
      title: 'Fitto Member',
      subtitle: "You're Special!",
      description: 'Joined the Fitto fitness and wellness family.',
      icon: Icons.verified_user_rounded,
      iconColor: AppColors.lavender,
      bgColor: AppColors.lavenderLight,
      isUnlocked: true,
      unlockedDate: 'Unlocked Sep 2026',
      currentProgress: 1,
      totalRequired: 1,
    ),
    AchievementItem(
      id: 'ach_5',
      title: 'Hydro Champion',
      subtitle: 'Well Hydrated',
      description: 'Reached 3,000ml water intake 5 days in a row.',
      icon: Icons.water_drop_rounded,
      iconColor: Color(0xFF0284C7),
      bgColor: Color(0xFFE0F2FE),
      isUnlocked: true,
      unlockedDate: 'Unlocked yesterday',
      currentProgress: 5,
      totalRequired: 5,
    ),
    AchievementItem(
      id: 'ach_6',
      title: 'Early Bird',
      subtitle: 'Sunrise Power',
      description: 'Completed a workout before 7:00 AM.',
      icon: Icons.wb_sunny_rounded,
      iconColor: Color(0xFFD97706),
      bgColor: Color(0xFFFEF3C7),
      isUnlocked: true,
      unlockedDate: 'Unlocked 5 days ago',
      currentProgress: 1,
      totalRequired: 1,
    ),
    AchievementItem(
      id: 'ach_7',
      title: 'Century Club',
      subtitle: '100 Workouts',
      description: 'Reach a milestone of 100 finished training sessions.',
      icon: Icons.emoji_events_rounded,
      iconColor: Color(0xFFF59E0B),
      bgColor: Color(0xFFFEF3C7),
      isUnlocked: false,
      currentProgress: 42,
      totalRequired: 100,
    ),
    AchievementItem(
      id: 'ach_8',
      title: '30-Day Master',
      subtitle: 'Consistency King',
      description: 'Maintain an uninterrupted 30-day fitness streak.',
      icon: Icons.military_tech_rounded,
      iconColor: Color(0xFF8B5CF6),
      bgColor: Color(0xFFF3E8FF),
      isUnlocked: false,
      currentProgress: 18,
      totalRequired: 30,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void loadProfile() async {
    try {
      final u = await getUserProfileUseCase.execute();
      user.value = u;
      userName.value = u.name;
      userEmail.value = u.email;
      goalTitle.value = u.goal;
      goalProgress.value = u.goalProgress;
    } catch (_) {}
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }

  Future<void> pickProfilePicture(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked != null) {
        avatarFile.value = File(picked.path);
        Get.snackbar(
          'Photo Updated',
          'Your profile photo has been updated.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.primaryMint,
          colorText: AppColors.black,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Upload Failed',
        'Could not access photo: $e',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    }
  }

  void showPictureSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Upload Profile Photo',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Take a photo or choose from your gallery',
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMintLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryMintDark,
                    size: 22,
                  ),
                ),
                title: Text(
                  'Take Photo',
                  style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Use your device camera',
                  style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                onTap: () {
                  Navigator.pop(ctx);
                  pickProfilePicture(ImageSource.camera);
                },
              ),
              const Divider(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: Color(0xFF0284C7),
                    size: 22,
                  ),
                ),
                title: Text(
                  'Choose from Gallery',
                  style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Upload from photo library',
                  style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                onTap: () {
                  Navigator.pop(ctx);
                  pickProfilePicture(ImageSource.gallery);
                },
              ),
              if (avatarFile.value != null) ...[
                const Divider(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFDC2626),
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Remove Photo',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  subtitle: Text(
                    'Reset to default avatar',
                    style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    avatarFile.value = null;
                    avatarPath.value = AppAssets.userAvatar;
                    Navigator.pop(ctx);
                    Get.snackbar(
                      'Photo Removed',
                      'Profile picture reset to default avatar.',
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 14,
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void onRecentActivityViewAll() {
    Get.toNamed(AppRoutes.activityHistory);
  }

  void onTileTap(String tileTitle) {
    switch (tileTitle) {
      case 'Workout Plan':
        Get.toNamed(AppRoutes.workouts);
        break;
      case 'Nutrition Plan':
        Get.toNamed(AppRoutes.nutrition);
        break;
      case 'My Orders':
        Get.toNamed(AppRoutes.cart);
        break;
      case 'Health Stats':
        Get.toNamed(AppRoutes.progress);
        break;
      default:
        break;
    }
  }

  // ==========================================
  // 1. EDIT PROFILE MODAL
  // ==========================================
  void showEditProfileSheet(BuildContext context) {
    final nameCtrl = TextEditingController(text: userName.value);
    final emailCtrl = TextEditingController(text: userEmail.value);
    final phoneCtrl = TextEditingController(text: userPhone.value);
    final heightCtrl = TextEditingController(text: userHeight.value.toString());
    final weightCtrl = TextEditingController(text: userWeight.value.toString());
    final selectedGender = userGender.value.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Edit Profile',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Avatar Preview (Tappable to upload)
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => showPictureSourceSheet(ctx),
                        child: Stack(
                          children: [
                            Obx(() {
                              final ImageProvider imgProvider = avatarFile.value != null
                                  ? FileImage(avatarFile.value!)
                                  : AssetImage(avatarPath.value) as ImageProvider;
                              return Container(
                                width: 78,
                                height: 78,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: imgProvider,
                                    fit: BoxFit.cover,
                                  ),
                                  border: Border.all(color: AppColors.primaryMint, width: 2.5),
                                  boxShadow: AppColors.softCardShadow,
                                ),
                              );
                            }),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryMint,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 13,
                                  color: AppColors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () => showPictureSourceSheet(ctx),
                        child: Text(
                          'Upload / Change Photo',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryMintDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Full Name
                _buildSheetTextField('Full Name', nameCtrl, Icons.person_outline_rounded),
                const SizedBox(height: 12),

                // Email (Read-only)
                _buildSheetTextField(
                  'Email Address',
                  emailCtrl,
                  Icons.mail_outline_rounded,
                  isEditable: false,
                ),
                const SizedBox(height: 12),

                // Phone
                _buildSheetTextField('Phone Number', phoneCtrl, Icons.phone_outlined),
                const SizedBox(height: 12),

                // Height & Weight row
                Row(
                  children: [
                    Expanded(
                      child: _buildSheetTextField('Height (cm)', heightCtrl, Icons.straighten_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSheetTextField('Weight (kg)', weightCtrl, Icons.monitor_weight_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Gender Selection
                Text(
                  'Gender',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: ['Male', 'Female', 'Other'].map((g) {
                    return Obx(() {
                      final isSel = selectedGender.value == g;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(g),
                          selected: isSel,
                          onSelected: (_) => selectedGender.value = g,
                          selectedColor: AppColors.primaryMint,
                          backgroundColor: const Color(0xFFF3F4F7),
                          labelStyle: GoogleFonts.outfit(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w500,
                            color: isSel ? AppColors.black : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      );
                    });
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Save Changes CTA
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isNotEmpty) {
                        userName.value = nameCtrl.text.trim();
                        // Update Home Controller greeting if active
                        if (Get.isRegistered<HomeController>()) {
                          Get.find<HomeController>().userName.value = userName.value.split(' ').first;
                        }
                      }
                      if (phoneCtrl.text.trim().isNotEmpty) {
                        userPhone.value = phoneCtrl.text.trim();
                      }
                      userGender.value = selectedGender.value;
                      if (Get.isRegistered<HomeController>()) {
                        Get.find<HomeController>().userGender.value = selectedGender.value;
                      }
                      MockDataSource.currentUser = MockDataSource.currentUser.copyWith(
                        gender: selectedGender.value,
                        name: userName.value,
                      );
                      if (int.tryParse(heightCtrl.text) != null) {
                        userHeight.value = int.parse(heightCtrl.text);
                      }
                      if (double.tryParse(weightCtrl.text) != null) {
                        userWeight.value = double.parse(weightCtrl.text);
                      }

                      Navigator.pop(ctx);
                      Get.snackbar(
                        'Profile Updated',
                        'Your profile details have been saved successfully.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColors.primaryMint,
                        colorText: AppColors.black,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 14,
                        duration: const Duration(seconds: 2),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryMint,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Save Changes',
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // 2. EDIT GOAL MODAL
  // ==========================================
  void showEditGoalSheet(BuildContext context) {
    final selectedGoal = goalTitle.value.obs;
    final selectedSub = goalSubtitle.value.obs;
    final progressVal = goalProgress.value.obs;
    final selectedDays = goalTargetDays.value.obs;

    final goalPresets = [
      'Build a Healthier You',
      'Lose Weight & Burn Fat',
      'Build Lean Muscle',
      'Improve Cardio & Stamina',
      'Body Tone & Mobility',
    ];

    final quotePresets = [
      'Stay consistent and keep going!',
      '1% better every single day!',
      'Crush your goals with discipline!',
      'Eat clean, train hard, recover well!',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Customize Your Goal',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Text(
                  'Select Fitness Goal',
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: goalPresets.map((g) {
                    return Obx(() {
                      final isSel = selectedGoal.value == g;
                      return ChoiceChip(
                        label: Text(g),
                        selected: isSel,
                        onSelected: (_) => selectedGoal.value = g,
                        selectedColor: AppColors.primaryMint,
                        backgroundColor: const Color(0xFFF3F4F7),
                        labelStyle: GoogleFonts.outfit(
                          fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                          color: isSel ? AppColors.black : AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      );
                    });
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Goal Completion Percentage Slider
                Obx(() => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Current Progress',
                          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryMintLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${(progressVal.value * 100).toInt()}%',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryMintDark,
                            ),
                          ),
                        ),
                      ],
                    )),
                Obx(
                  () => Slider(
                    value: progressVal.value,
                    min: 0.1,
                    max: 1.0,
                    divisions: 18,
                    activeColor: AppColors.primaryMint,
                    inactiveColor: const Color(0xFFE5E7EB),
                    onChanged: (v) => progressVal.value = v,
                  ),
                ),
                const SizedBox(height: 12),

                // Workouts Per Week
                Text(
                  'Target Workout Frequency',
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ['3 days/week', '4 days/week', '5 days/week', '6 days/week'].map((d) {
                    return Obx(() {
                      final isSel = selectedDays.value == d;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(d.split(' ').first),
                          selected: isSel,
                          onSelected: (_) => selectedDays.value = d,
                          selectedColor: AppColors.primaryMint,
                          backgroundColor: const Color(0xFFF3F4F7),
                          labelStyle: GoogleFonts.outfit(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? AppColors.black : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    });
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Motivational Subtitle
                Text(
                  'Daily Motivation Quote',
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: quotePresets.map((q) {
                    return Obx(() {
                      final isSel = selectedSub.value == q;
                      return ChoiceChip(
                        label: Text(q),
                        selected: isSel,
                        onSelected: (_) => selectedSub.value = q,
                        selectedColor: AppColors.primaryMint,
                        backgroundColor: const Color(0xFFF3F4F7),
                        labelStyle: GoogleFonts.outfit(
                          fontWeight: isSel ? FontWeight.w800 : FontWeight.w500,
                          color: isSel ? AppColors.black : AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      );
                    });
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Save Goal Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      goalTitle.value = selectedGoal.value;
                      goalSubtitle.value = selectedSub.value;
                      goalProgress.value = progressVal.value;
                      goalTargetDays.value = selectedDays.value;

                      Navigator.pop(ctx);
                      Get.snackbar(
                        'Goal Updated',
                        'Your fitness goal has been customized successfully.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColors.primaryMint,
                        colorText: AppColors.black,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 14,
                        duration: const Duration(seconds: 2),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryMint,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Save Goal',
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // 3. FITTO PLUS UPGRADE FLOW
  // ==========================================
  void showUpgradePlansSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.86,
          decoration: const BoxDecoration(
            color: Color(0xFF0C241B),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Title and VIP Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF144634),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text('👑', style: TextStyle(fontSize: 24)),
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
                                'Fitto ',
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Plus',
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryMint,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Unlock unlimited coaching, meal plans & exclusive perks',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: const Color(0xFFB1D4C7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Benefits Checklist
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF13382B),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF1D5441)),
                        ),
                        child: Column(
                          children: [
                            _buildBenefitRow(Icons.bolt_rounded, 'Personalized AI Workouts & Training Calendar'),
                            const SizedBox(height: 10),
                            _buildBenefitRow(Icons.restaurant_menu_rounded, 'Custom Macro & Nutrition Meal Plans'),
                            const SizedBox(height: 10),
                            _buildBenefitRow(Icons.local_offer_rounded, 'Flat 20% OFF all Fitto Shop Gear & Snacks'),
                            const SizedBox(height: 10),
                            _buildBenefitRow(Icons.insights_rounded, 'In-depth Health Analytics & Recovery Biometrics'),
                            const SizedBox(height: 10),
                            _buildBenefitRow(Icons.verified_rounded, 'Fitto Plus VIP Crown Badge & Priority 24/7 Coaching'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      Text(
                        'Select Your Membership Plan',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Plan Cards
                      ...subscriptionPlans.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final plan = entry.value;

                        return Obx(() {
                          final isSelected = selectedPlanIndex.value == idx;
                          return GestureDetector(
                            onTap: () => selectedPlanIndex.value = idx,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF154E3A) : const Color(0xFF13382B),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryMint : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Radio Circle
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected ? AppColors.primaryMint : Colors.white38,
                                        width: 2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? Center(
                                            child: Container(
                                              width: 12,
                                              height: 12,
                                              decoration: const BoxDecoration(
                                                color: AppColors.primaryMint,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              plan.title,
                                              style: GoogleFonts.outfit(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                            ),
                                            if (plan.badge != null) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryMint,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  plan.badge!,
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors.black,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          plan.billingPeriod,
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            color: const Color(0xFFB1D4C7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Price
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        plan.price,
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryMint,
                                        ),
                                      ),
                                      if (plan.originalPrice != null)
                                        Text(
                                          plan.originalPrice!,
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            color: Colors.white38,
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        });
                      }),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Bottom CTA Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Obx(() {
                  final plan = subscriptionPlans[selectedPlanIndex.value];
                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isUpgrading.value ? null : () => _executeUpgrade(ctx, plan),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMint,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: isUpgrading.value
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: AppColors.black, strokeWidth: 2.5),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('👑', style: TextStyle(fontSize: 16)),
                                const SizedBox(width: 8),
                                Text(
                                  'Upgrade Now (${plan.price})',
                                  style: GoogleFonts.outfit(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.black,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  void _executeUpgrade(BuildContext ctx, SubscriptionPlan plan) async {
    isUpgrading.value = true;
    await Future.delayed(const Duration(milliseconds: 1200));
    isUpgrading.value = false;

    isPlusMember.value = true;
    userRole.value = 'Fitto Plus Member';
    activePlan.value = '${plan.title} (Renews Oct 2027)';

    Get.back();

    // Show celebration dialog
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D3325), Color(0xFF144634)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('👑', style: TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Welcome to Fitto Plus! 🎉',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'You are now an active VIP member. All personalized workouts, diet plans, and 20% shop discounts have been unlocked!',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMint,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    'Start Exploring Plus Perks',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showManagePlanSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('👑', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        'Active Fitto Plus',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryMintLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'ACTIVE',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryMintDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Plan: ${activePlan.value.isNotEmpty ? activePlan.value : 'Annual Membership'}',
                style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                'Next billing date: 05 Oct 2027 • Auto-renewal active',
                style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 5. ALL ACHIEVEMENTS BOTTOM SHEET
  // ==========================================
  void showAllAchievementsSheet(BuildContext context) {
    final filterTab = 0.obs; // 0: All, 1: Unlocked, 2: In Progress

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.82,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Achievements',
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${allAchievements.where((a) => a.isUnlocked).length}/${allAchievements.length}',
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFD97706),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Unlock badges by working out and eating healthy',
                        style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Filter Chips (All, Unlocked, In Progress)
              Obx(
                () => Row(
                  children: [
                    _buildAchFilterChip('All', 0, filterTab),
                    const SizedBox(width: 8),
                    _buildAchFilterChip('Unlocked (${allAchievements.where((a) => a.isUnlocked).length})', 1, filterTab),
                    const SizedBox(width: 8),
                    _buildAchFilterChip('In Progress (${allAchievements.where((a) => !a.isUnlocked).length})', 2, filterTab),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Expanded(
                child: Obx(() {
                  final tab = filterTab.value;
                  final list = allAchievements.where((a) {
                    if (tab == 1) return a.isUnlocked;
                    if (tab == 2) return !a.isUnlocked;
                    return true;
                  }).toList();

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (context, idx) {
                      final item = list[idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: item.isUnlocked ? AppColors.white : const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: item.isUnlocked ? AppColors.softCardShadow : null,
                          border: Border.all(
                            color: item.isUnlocked ? const Color(0xFFE5E7EB) : const Color(0xFFF3F4F6),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: item.isUnlocked ? item.bgColor : const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                item.icon,
                                color: item.isUnlocked ? item.iconColor : const Color(0xFF9CA3AF),
                                size: 24,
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
                                        item.title,
                                        style: GoogleFonts.outfit(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: item.isUnlocked ? AppColors.textPrimary : AppColors.textSecondary,
                                        ),
                                      ),
                                      if (item.isUnlocked) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.primaryMintDark),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.description,
                                    style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 6),
                                  if (item.isUnlocked && item.unlockedDate != null)
                                    Text(
                                      item.unlockedDate!,
                                      style: GoogleFonts.outfit(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryMintDark,
                                      ),
                                    )
                                  else
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(3),
                                            child: LinearProgressIndicator(
                                              value: item.currentProgress / item.totalRequired,
                                              minHeight: 5,
                                              backgroundColor: const Color(0xFFE5E7EB),
                                              valueColor: const AlwaysStoppedAnimation(AppColors.primaryMint),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${item.currentProgress}/${item.totalRequired}',
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBenefitRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primaryMint.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: AppColors.primaryMint),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAchFilterChip(String label, int index, RxInt currentTab) {
    final isSel = currentTab.value == index;
    return GestureDetector(
      onTap: () => currentTab.value = index,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSel ? AppColors.primaryMint : const Color(0xFFF3F4F7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
            color: isSel ? AppColors.black : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSheetTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isEditable = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (!isEditable)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline_rounded, size: 10, color: Color(0xFF6B7280)),
                    const SizedBox(width: 3),
                    Text(
                      'Read-only',
                      style: GoogleFonts.outfit(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: isEditable ? const Color(0xFFF3F4F7) : const Color(0xFFECEEF2),
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isEditable ? AppColors.textSecondary : const Color(0xFF9CA3AF),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: isEditable,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isEditable ? AppColors.textPrimary : const Color(0xFF6B7280),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (!isEditable)
                const Icon(
                  Icons.lock_rounded,
                  size: 14,
                  color: Color(0xFF9CA3AF),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
