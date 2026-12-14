import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_app_bar.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../../../core/widgets/fitto_circular_progress.dart';
import '../../../core/widgets/fitto_section_header.dart';
import '../../main/controllers/main_controller.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  final bool isEmbedded;
  const HomeView({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: isEmbedded
          ? null
          : const FittoBottomNavigation(currentIndex: 0),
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
              // Top Header (Logo + Bell + Avatar)
              FittoAppBar.homeHeader(
                notificationCount: 1,
                onNotificationTap: controller.onNotificationsTap,
                onProfileTap: controller.onProfileTap,
              ),
              const SizedBox(height: 16),

              // Greeting Section & Character Lottie Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _GreetingPill(),
                        const SizedBox(height: 6),
                        Obx(
                          () => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Hello, ',
                                style: GoogleFonts.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  controller.userName.value,
                                  style: GoogleFonts.outfit(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryMintDark,
                                    letterSpacing: -0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const _WavingHand(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppColors.primaryMint,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryMint.withValues(
                                      alpha: 0.6,
                                    ),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Stay consistent, stay stronger!',
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Character Lottie Animation with glowing stage backdrop
                  Obx(
                    () => _LottieCharacterStage(
                      asset: controller.genderLottieAsset,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Hero Banner Card: "Let's Build a Healthier You"
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE4F9F0), Color(0xFFF2EAFE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lavender.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth;
                    // Artwork sits on the right, taking ~46% of card width
                    final imgWidth = (cardWidth * 0.46).clamp(135.0, 230.0);
                    // Safe right padding so text never touches or overlaps the artwork
                    final contentRightPadding = imgWidth + 6;

                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        // Equipment 3D illustration sitting on the right
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: imgWidth,
                          child: Image.asset(
                            AppAssets.heroEquipment,
                            fit: BoxFit.contain,
                            alignment: Alignment.centerRight,
                          ),
                        ),
                        // Text & Action Content on the left
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            18,
                            16,
                            contentRightPadding,
                            16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.outfit(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                    ),
                                    children: const [
                                      TextSpan(
                                        text: "Let's Build a\n",
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      TextSpan(
                                        text: "Healthier You",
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
                                'Track workouts, nutrition, stay active and achieve your goals with Fitto.',
                                style: GoogleFonts.outfit(
                                  fontSize: 10.5,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: controller.onStartWorkout,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.black,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.black.withValues(
                                          alpha: 0.12,
                                        ),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Start Workout',
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: AppColors.white,
                                        size: 13,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Today's Goal Card
              GestureDetector(
                onTap: controller.onActivityTap,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header Row: Today's Goal & View Details ->
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Goal",
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          GestureDetector(
                            onTap: controller.onActivityTap,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "View Details",
                                  style: GoogleFonts.outfit(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF8E9BAE),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: Color(0xFF8E9BAE),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Card Body: Circular Progress + Divider + 3 Stat Rows
                      Obx(() {
                        const stepsTarget = 12000;
                        const calTarget = 500;
                        const minTarget = 60;
                        final stepsProgress =
                            controller.steps.value / stepsTarget;
                        final calProgress =
                            controller.calories.value / calTarget;
                        final minProgress =
                            controller.activeMinutes.value / minTarget;

                        return Row(
                          children: [
                            // Left: Circular Progress Ring
                            FittoCircularProgress(
                              percentage: controller.todayGoalPercentage.value,
                              size: 106,
                              strokeWidth: 10,
                              progressColor: AppColors.primaryMint,
                              backgroundColor: const Color(0xFFEEF2F6),
                              duration: const Duration(milliseconds: 1400),
                              curve: Curves.easeOutCubic,
                              builder: (ctx, animVal, _) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${(animVal * 100).round()}%',
                                    style: GoogleFonts.outfit(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Complete',
                                    style: GoogleFonts.outfit(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Vertical Divider
                            Container(
                              height: 104,
                              width: 1,
                              color: const Color(0xFFEBEFF4),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            // Right: 3 Metric Progress Rows
                            Expanded(
                              child: Column(
                                children: [
                                  _AnimatedMetricRow(
                                    icon: Icons.directions_walk_rounded,
                                    iconColor: const Color(0xFF2979FF),
                                    iconBgColor: const Color(0xFFEBF3FF),
                                    currentValue: '${controller.steps.value}',
                                    targetValue: '$stepsTarget',
                                    unit: 'steps',
                                    progress: stepsProgress,
                                    progressColor: const Color(0xFF007AFF),
                                    delay: const Duration(milliseconds: 450),
                                  ),
                                  const SizedBox(height: 12),
                                  _AnimatedMetricRow(
                                    icon: Icons.local_fire_department_rounded,
                                    iconColor: const Color(0xFFFF5722),
                                    iconBgColor: const Color(0xFFFFF0EB),
                                    currentValue:
                                        '${controller.calories.value}',
                                    targetValue: '$calTarget',
                                    unit: 'kcal',
                                    progress: calProgress,
                                    progressColor: const Color(0xFFFF6D00),
                                    delay: const Duration(milliseconds: 600),
                                  ),
                                  const SizedBox(height: 12),
                                  _AnimatedMetricRow(
                                    icon: Icons.access_time_rounded,
                                    iconColor: const Color(0xFF007AFF),
                                    iconBgColor: const Color(0xFFEBF3FF),
                                    currentValue:
                                        '${controller.activeMinutes.value}',
                                    targetValue: '$minTarget',
                                    unit: 'mins',
                                    progress: minProgress,
                                    progressColor: const Color(0xFF007AFF),
                                    delay: const Duration(milliseconds: 750),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Recommended for You Header
              FittoSectionHeader(
                title: 'Recommended for You',
                actionText: 'See All',
                onActionTap: () {
                  if (Get.isRegistered<MainController>()) {
                    Get.find<MainController>().changeTab(1);
                  } else {
                    Get.toNamed(AppRoutes.workouts);
                  }
                },
              ),
              const SizedBox(height: 8),

              // Recommended Workouts Horizontal List
              SizedBox(
                height: 165,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildRecommendedWorkoutCard(
                      imageAsset: AppAssets.recFullBody,
                      onTap: () => Get.toNamed(
                        AppRoutes.workoutDetails,
                        arguments: 'Full Body Workout',
                      ),
                    ),
                    const SizedBox(width: 14),
                    _buildRecommendedWorkoutCard(
                      imageAsset: AppAssets.recYoga,
                      onTap: () => Get.toNamed(
                        AppRoutes.workoutDetails,
                        arguments: 'Yoga & Mobility',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Your Progress Header
              FittoSectionHeader(
                title: 'Your Progress',
                actionText: 'See Details',
                onActionTap: () {
                  if (Get.isRegistered<MainController>()) {
                    Get.find<MainController>().changeTab(3);
                  } else {
                    Get.toNamed(AppRoutes.progress);
                  }
                },
              ),
              const SizedBox(height: 6),

              // Progress Week Tracker Card
              GestureDetector(
                onTap: () {
                  if (Get.isRegistered<MainController>()) {
                    Get.find<MainController>().changeTab(3);
                  } else {
                    Get.toNamed(AppRoutes.progress);
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryMintLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bar_chart_rounded,
                          color: AppColors.primaryMintDark,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'This Week',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            "You're doing great!",
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Mon to Sat days circles
                      Row(
                        children: [
                          _buildDayProgress('Mon', isChecked: true),
                          _buildDayProgress('Tue', isChecked: true),
                          _buildDayProgress('Wed', isChecked: true),
                          _buildDayProgress('Thu', isChecked: false),
                          _buildDayProgress('Fri', isChecked: false),
                          _buildDayProgress('Sat', isChecked: false),
                        ],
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

  // Removed in favour of _AnimatedMetricRow StatefulWidget below.

  Widget _buildRecommendedWorkoutCard({
    required String imageAsset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Image.asset(imageAsset, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget _buildDayProgress(String day, {required bool isChecked}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChecked
                  ? AppColors.primaryMint
                  : const Color(0xFFECEEF3),
            ),
            child: isChecked
                ? const Icon(
                    Icons.check_rounded,
                    color: AppColors.white,
                    size: 14,
                  )
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            day,
            style: GoogleFonts.outfit(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WavingHand extends StatefulWidget {
  const _WavingHand();

  @override
  State<_WavingHand> createState() => _WavingHandState();
}

class _WavingHandState extends State<_WavingHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    )..repeat();

    _animation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: -0.25,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -0.25,
          end: 0.25,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.25,
          end: -0.20,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -0.20,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.0), weight: 10),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value,
          alignment: const Alignment(0.4, 0.85),
          child: child,
        );
      },
      child: const Text('👋', style: TextStyle(fontSize: 22)),
    );
  }
}

// ─── Greeting Pill Badge ───────────────────────────────────────────────────

class _GreetingPill extends StatelessWidget {
  const _GreetingPill();

  String _getGreetingText(int hour) {
    if (hour >= 5 && hour < 12) return 'Good Morning';
    if (hour >= 12 && hour < 17) return 'Good Afternoon';
    if (hour >= 17 && hour < 22) return 'Good Evening';
    return 'Welcome Back';
  }

  IconData _getGreetingIcon(int hour) {
    if (hour >= 5 && hour < 12) return Icons.wb_sunny_rounded;
    if (hour >= 12 && hour < 17) return Icons.wb_sunny_outlined;
    if (hour >= 17 && hour < 22) return Icons.nights_stay_rounded;
    return Icons.auto_awesome_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final isDay = hour >= 5 && hour < 17;

    final bgColors = isDay
        ? const [Color(0xFFFEF3C7), Color(0xFFFFFBEB)]
        : const [Color(0xFFEDE9FE), Color(0xFFF5F3FF)];
    final borderColor = isDay
        ? const Color(0xFFFDE68A)
        : const Color(0xFFDDD6FE);
    final iconColor = isDay ? const Color(0xFFD97706) : const Color(0xFF7C3AED);
    final textColor = isDay ? const Color(0xFFB45309) : const Color(0xFF6D28D9);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getGreetingIcon(hour), size: 13, color: iconColor),
          const SizedBox(width: 5),
          Text(
            _getGreetingText(hour),
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Character Lottie Stage with Glowing Backdrop ──────────────────────────

class _LottieCharacterStage extends StatelessWidget {
  final String asset;

  const _LottieCharacterStage({required this.asset});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 124,
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 1. Ambient Background Stage Card
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE8FAF2), // Soft fresh mint
                    Color(0xFFFEF5E7), // Warm sunny sunrise amber
                  ],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryMint.withValues(alpha: 0.14),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),

          // 2. Soft Ambient Spotlight Halo behind Character
          Positioned(
            top: 10,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.95),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
                border: Border.all(
                  color: AppColors.primaryMint.withValues(alpha: 0.18),
                  width: 1.2,
                ),
              ),
            ),
          ),

          // 3. Grounded Pedestal Shadow beneath the character platform
          Positioned(
            bottom: 7,
            child: Container(
              width: 78,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryMintDark.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // 4. Floating Trophy / Energy Spark Accent at top-right
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 11,
                color: Color(0xFFF59E0B),
              ),
            ),
          ),

          // 5. The Lottie Animation
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Lottie.asset(
                asset,
                fit: BoxFit.contain,
                repeat: true,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Animated Metric Row ────────────────────────────────────────────────────

class _AnimatedMetricRow extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String currentValue;
  final String targetValue;
  final String unit;
  final double progress;
  final Color progressColor;
  final Duration delay;

  const _AnimatedMetricRow({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.currentValue,
    required this.targetValue,
    required this.unit,
    required this.progress,
    required this.progressColor,
    this.delay = const Duration(milliseconds: 400),
  });

  @override
  State<_AnimatedMetricRow> createState() => _AnimatedMetricRowState();
}

class _AnimatedMetricRowState extends State<_AnimatedMetricRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    // Delay start to ensure screen is visible after navigation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward(from: 0.0);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.progress.clamp(0.0, 1.0);
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final animVal = target * _animation.value;
        final percentInt = (animVal * 100).round();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: widget.iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 17),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: widget.currentValue,
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: ' /${widget.targetValue}',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF9EA8B6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          widget.unit,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF8E9BAE),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: animVal,
                            minHeight: 5,
                            backgroundColor: const Color(0xFFEEF2F6),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              widget.progressColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 28,
                        child: Text(
                          '$percentInt%',
                          textAlign: TextAlign.end,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF8E9BAE),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
