import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/dumbbell_3d_widget.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_primary_button.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: Stack(
          children: [
            // Full-screen ambient background shapes (top-right mint glow & bottom waves flowing below carousel indicators)
            Positioned.fill(
              child: Obx(() {
                if (controller.currentPage.value == 0) {
                  return const CustomPaint(painter: _SplashBackgroundPainter());
                }
                return const SizedBox.shrink();
              }),
            ),

            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: controller.pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: controller.onPageChanged,
                      children: [_buildPage1(), _buildPage2(), _buildPage3()],
                    ),
                  ),
                  // Pinned persistent stationary bottom navigation bar (sits directly on top of the bottom waves)
                  Obx(
                    () => _buildBottomNavigation(controller.currentPage.value),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // PAGE 1: splash-1.png
  // ==========================================
  Widget _buildPage1() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingScreen,
        10,
        AppDimensions.paddingScreen,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header: Fitto Logo & Skip Pill Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fitto Logo with "Your Fitness Companion" subtitle
              const FittoLogo(fontSize: 27, showSubtitle: true),

              // Skip button pill
              // GestureDetector(
              //   onTap: controller.skip,
              //   behavior: HitTestBehavior.opaque,
              //   child: Container(
              //     margin: const EdgeInsets.only(top: 4),
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 16,
              //       vertical: 6.5,
              //     ),
              //     decoration: BoxDecoration(
              //       color: const Color(0xFFEFF1F7),
              //       borderRadius: BorderRadius.circular(20),
              //     ),
              //     child: Text(
              //       'Skip',
              //       style: GoogleFonts.outfit(
              //         fontSize: 13,
              //         fontWeight: FontWeight.w600,
              //         color: const Color(0xFF1E2128),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),

          const SizedBox(height: 14),

          // Hero Card matching splash-1
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF121417),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: LayoutBuilder(
                  builder: (context, cardConstraints) {
                    final cWidth = cardConstraints.maxWidth;
                    final cHeight = cardConstraints.maxHeight;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. Hero Card Background Asset (rounded dark card with abstract pastel shapes)
                        Positioned.fill(
                          child: Image.asset(
                            AppAssets.onboardingCardBackground,
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                          ),
                        ),

                        // 2. Dumbbells Artwork Asset (mint behind, lavender in front)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          width: cWidth * 0.65,
                          height: cHeight * 0.72,
                          child: Image.asset(
                            AppAssets.splashDumbbells,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomRight,
                          ),
                        ),

                        // 3. Right-side Three Circular White Badges
                        Positioned(
                          top: cHeight * 0.05,
                          right: 22,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildBadgeCircle(
                                icon: Icons.bar_chart_rounded,
                                color: const Color(0xFF1E2128),
                                size: 24,
                              ),
                              const SizedBox(height: 13),
                              _buildBadgeCircle(
                                icon: Icons.favorite_rounded,
                                color: const Color(0xFFFF4B55),
                                size: 20,
                              ),
                              const SizedBox(height: 13),
                              _buildBadgeCircle(
                                icon: Icons.trending_up_rounded,
                                color: AppColors.primaryMint,
                                size: 22,
                              ),
                            ],
                          ),
                        ),

                        // 4. Headline and Description (Upper-Left)
                        Positioned(
                          top: cHeight * 0.065,
                          left: 24,
                          right: cWidth * 0.30,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: GoogleFonts.outfit(
                                    fontSize: cHeight > 420 ? 35 : 30,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                    letterSpacing: -0.5,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: 'Smarter\n',
                                      style: TextStyle(color: AppColors.white),
                                    ),
                                    TextSpan(
                                      text: 'Fitness\n',
                                      style: TextStyle(
                                        color: AppColors.primaryMint,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Everyday',
                                      style: TextStyle(color: AppColors.white),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Track your activity,\nworkouts, nutrition\nand more in one place.',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFFBAC0CF),
                                  height: 1.4,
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
            ),
          ),

          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildBadgeCircle({
    required IconData icon,
    required Color color,
    required double size,
  }) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: size),
    );
  }

  // ==========================================
  // PAGE 2: splash-2.png
  // ==========================================
  Widget _buildPage2() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingScreen,
        0,
        AppDimensions.paddingScreen,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // Top Skip Button
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: controller.skip,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pillInactive,
                  borderRadius: BorderRadius.circular(20),
                ),
                // child: Text(
                //   'Skip',
                //   style: GoogleFonts.outfit(
                //     fontSize: 13,
                //     fontWeight: FontWeight.w600,
                //     color: AppColors.textPrimary,
                //   ),
                // ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Hero Header: Big bold title on left, dumbbell image top-right overlapping
          SizedBox(
            height: 180,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Dumbbell image positioned top-right, overlapping outside
                Positioned(
                  right: -AppDimensions.paddingScreen + 0,
                  top: -10,
                  width: 175,
                  height: 175,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                      ),
                      image: const DecorationImage(
                        image: AssetImage(AppAssets.s2Dumbbells),
                        fit: BoxFit.cover,
                      ),
                    ),
                    // child: Image.asset(
                    //   AppAssets.s2Dumbbells,
                    //   fit: BoxFit.contain,
                    //   alignment: Alignment.topRight,
                    // ),
                  ),
                ),

                // Title block (left side, behind dumbbells)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 145,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'All You Need for a',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Healthier\n',
                              style: TextStyle(
                                fontSize: 34,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            TextSpan(
                              text: 'Happier You',
                              style: TextStyle(
                                fontSize: 34,
                                color: AppColors.primaryMint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Description text below the title
                Positioned(
                  bottom: 4,
                  left: 0,
                  right: 0,
                  child: Text(
                    'Track your workouts, stay active, eat better and build lasting habits with Fitto.',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Card 1: Track Your Activity ──
          Container(
            height: 110,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.primaryMintLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon tile
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    color: AppColors.primaryMintDark,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),

                // Text
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Track\nYour Activity',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Steps, calories, workouts and more in one place.',
                        style: GoogleFonts.outfit(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Step gauge
                const _StepGaugeWidget(),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Card 2: Personalized Workouts ──
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.lavenderLight,
              borderRadius: BorderRadius.circular(24),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                const SizedBox(width: 16),

                // Icon tile
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.fitness_center_rounded,
                    color: AppColors.lavender,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),

                // Text
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personalized\nWorkouts',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Plans for your goals and fitness level.',
                        style: GoogleFonts.outfit(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                // Running girl image stacked on top of the background graphic
                SizedBox(
                  width: 115,
                  height: 110,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background graphic placed first with lowered opacity
                      // Opacity(
                      //   opacity: 0.55,
                      //   child: Image.asset(
                      //     AppAssets.runningGirlBg,
                      //     fit: BoxFit.cover,
                      //     alignment: Alignment.center,
                      //   ),
                      // ),
                      // Running girl image on top of background
                      Image.asset(
                        AppAssets.runningGirl,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Card 3: Nutrition Made Simple ──
          Container(
            height: 110,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.peachLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon tile
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.peach.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: AppColors.peach,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),

                // Text
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nutrition\nMade Simple',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track your meals and build healthier habits.',
                        style: GoogleFonts.outfit(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Food bowl + calorie badge
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipOval(
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: Image.asset(AppAssets.s2Food, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFFF5722),
                            size: 16,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '320',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            'kcal',
                            style: GoogleFonts.outfit(
                              fontSize: 9,
                              color: AppColors.textSecondary,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF1F3F6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Card 4: Sleep & Recovery ──
          Container(
            height: 110,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.blueLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon tile
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.blueAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.bedtime_rounded,
                    color: AppColors.blueAccent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),

                // Text
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sleep &\nRecovery',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Monitor rest and recovery to perform at your best.',
                        style: GoogleFonts.outfit(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Sleep duration badge
                Container(
                  width: 72,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.nights_stay_rounded,
                        color: AppColors.blueAccent,
                        size: 18,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '7h 42m',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'sleep',
                        style: GoogleFonts.outfit(
                          fontSize: 9,
                          color: AppColors.textSecondary,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ==========================================
  // PAGE 3: Animated Login Screen
  // ==========================================
  Widget _buildPage3() => const _Page3AnimatedLogin();

  Widget _buildBottomNavigation(int currentPage) {
    if (currentPage == 0) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingScreen,
          4,
          AppDimensions.paddingScreen,
          20,
        ),
        child: _SwipeToExploreWidget(
          pageController: controller.pageController,
          onSwipeComplete: controller.nextPage,
        ),
      );
    }

    if (currentPage == 1) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingScreen,
          6,
          AppDimensions.paddingScreen,
          14,
        ),
        child: Row(
          children: [
            // Left Back Button (returns to Page 1)
            FittoIconButton(
              size: 54,
              backgroundColor: AppColors.white,
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.black,
                size: 22,
              ),
              onPressed: controller.previousPage,
            ),
            const SizedBox(width: 12),

            // Primary "Get Started" Button (slides to Screen 3)
            Expanded(
              child: FittoPrimaryButton(
                text: 'Get Started',
                height: 54,
                onPressed: controller.nextPage,
              ),
            ),
          ],
        ),
      );
    }

    // Screen 3 is the animated login flow with its own integrated controls
    return const SizedBox.shrink();
  }
}

// ==========================================
// PAGE 3: ANIMATED LOGIN SCREEN
// ==========================================
class _Page3AnimatedLogin extends StatefulWidget {
  const _Page3AnimatedLogin();

  @override
  State<_Page3AnimatedLogin> createState() => _Page3AnimatedLoginState();
}

class _Page3AnimatedLoginState extends State<_Page3AnimatedLogin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  Worker? _pageWorker;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    final onboardingCtrl = Get.find<OnboardingController>();
    if (onboardingCtrl.currentPage.value == 2) {
      _animController.forward(from: 0.0);
    }

    _pageWorker = ever(onboardingCtrl.currentPage, (int page) {
      if (!mounted) return;
      if (page == 2) {
        _animController.forward(from: 0.0);
      } else {
        _animController.reset();
      }
    });
  }

  @override
  void dispose() {
    _pageWorker?.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8FBF4), // Brand Mint Light
            Color(0xFFFFFFFF), // Crisp Pearl White
            Color(0xFFF4F0FC), // Brand Lavender Light
            Color(0xFFECE4FA), // Soft Lavender Accent
          ],
          stops: [0.0, 0.35, 0.72, 1.0],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenW = constraints.maxWidth;
            final screenH = constraints.maxHeight;
            final centerX = screenW / 2;
            final centerY = screenH / 2;
            const dumbbellSize = 220.0;

            return AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                final t = _animController.value;

                // ── 1. Choreographed 3D Dumbbell Transformations ──
                double currentCenterX;
                double currentCenterY;
                double currentRotation;
                double currentScale;

                // Dynamic vertical centering:
                // Ensures the card sits in the middle of the screen
                const cardH = 500.0;
                final cardTop = math.max(105.0, (screenH - cardH) / 2);
                final headerTop = math.max(10.0, (cardTop - 88.0) / 2);
                final headerCenterY = headerTop + 44.0;
                final headerToCardGap = math.max(
                  10.0,
                  cardTop - headerTop - 88.0,
                );

                if (t <= 0.40) {
                  // Phase 1: Rising from bottom to screen center in a vertical spiral
                  final p = (t / 0.40).clamp(0.0, 1.0);
                  final curved = Curves.easeOutCubic.transform(p);

                  // Vertical spiral path:
                  // Starts wide (65px amplitude) and spirals inwards to 0 at center
                  final spiralRadius = (1.0 - curved) * 65.0;
                  final spiralAngle = (1.0 - curved) * 6.0 * math.pi;
                  final spiralOffsetX = math.sin(spiralAngle) * spiralRadius;
                  final spiralOffsetY =
                      math.cos(spiralAngle) * (spiralRadius * 0.35);

                  currentCenterX = centerX + spiralOffsetX;
                  currentCenterY =
                      ui.lerpDouble(screenH + 130, centerY, curved)! +
                      spiralOffsetY;
                  currentRotation = ui.lerpDouble(-2.0 * math.pi, 0.0, curved)!;
                  currentScale = ui.lerpDouble(0.70, 1.0, curved)!;
                } else if (t <= 0.52) {
                  // Phase 2: Animation stops at the middle of screen (pause)
                  // The 3D dumbbells hover and rotate in the center
                  currentCenterX = centerX;
                  currentCenterY = centerY;
                  currentRotation = 0.0;
                  currentScale = 1.0;
                } else if (t <= 0.78) {
                  // Phase 3: Moves up into top-left corner, gradually reducing size
                  final p = ((t - 0.52) / 0.26).clamp(0.0, 1.0);
                  final curved = Curves.easeInOutCubic.transform(p);
                  currentCenterX = ui.lerpDouble(centerX, 58.0, curved)!;
                  currentCenterY = ui.lerpDouble(
                    centerY,
                    headerCenterY,
                    curved,
                  )!;
                  currentRotation = ui.lerpDouble(0.0, -0.12, curved)!;
                  currentScale = ui.lerpDouble(1.0, 0.42, curved)!;
                } else {
                  // Phase 4: Resting in top-left corner beside "Welcome Back!"
                  currentCenterX = 58.0;
                  currentCenterY = headerCenterY;
                  currentRotation = -0.12;
                  currentScale = 0.42;
                }

                final currentX = currentCenterX - (dumbbellSize / 2);
                final currentY = currentCenterY - (dumbbellSize / 2);

                // ── 2. Login Screen Fields Animated Drop Down ──
                final loginProgress = ((t - 0.70) / 0.30).clamp(0.0, 1.0);
                final loginCurved = Curves.easeOutBack.transform(loginProgress);
                final loginOffsetY = ui.lerpDouble(-90.0, 0.0, loginCurved)!;
                final loginOpacity = loginProgress;

                return Stack(
                  children: [
                    // Ambient decorative background glows
                    Positioned(
                      top: -60,
                      right: -60,
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryMint.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 40,
                      left: -70,
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lavender.withValues(alpha: 0.18),
                        ),
                      ),
                    ),

                    // Dropping-Down Login Screen Fields (no skip / previous buttons)
                    if (loginProgress > 0.0)
                      Positioned.fill(
                        child: Opacity(
                          opacity: loginOpacity,
                          child: Transform.translate(
                            offset: Offset(0, loginOffsetY),
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: headerTop),
                                  // Welcome Title beside the top-left dumbbell
                                  Padding(
                                    padding: const EdgeInsets.only(left: 108),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        RichText(
                                          text: TextSpan(
                                            style: GoogleFonts.outfit(
                                              fontSize: 30,
                                              fontWeight: FontWeight.w800,
                                              height: 1.15,
                                            ),
                                            children: const [
                                              TextSpan(
                                                text: 'Welcome\n',
                                                style: TextStyle(
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              TextSpan(
                                                text: 'Back!',
                                                style: TextStyle(
                                                  color: AppColors.primaryMint,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Login to continue your fitness journey.',
                                          style: GoogleFonts.outfit(
                                            fontSize: 12.5,
                                            color: AppColors.textSecondary,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: headerToCardGap),

                                  // Form Card Container
                                  _buildLoginFormCard(authCtrl),
                                  SizedBox(height: math.max(24.0, cardTop)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Rotating & Flying 3D Dumbbells
                    Positioned(
                      left: currentX,
                      top: currentY,
                      child: Transform.rotate(
                        angle: currentRotation,
                        child: Transform.scale(
                          scale: currentScale,
                          alignment: Alignment.center,
                          child: const _Dumbbell3DView(size: dumbbellSize),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoginFormCard(AuthController authCtrl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        children: [
          // Login Header Pill (only Login text, Sign Up removed)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.primaryMintLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                'Login',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Email Address field
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.inputBackground,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.mail_outline_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: authCtrl.emailController,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Email Address',
                      hintStyle: GoogleFonts.outfit(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Password field
          Obx(
            () => Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: authCtrl.passwordController,
                      obscureText: authCtrl.isPasswordHidden.value,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: GoogleFonts.outfit(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: authCtrl.togglePasswordVisibility,
                    child: Icon(
                      authCtrl.isPasswordHidden.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Forgot Password
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Forgot Password?',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Submit Button
          Obx(
            () => FittoPrimaryButton(
              text: 'Login',
              height: 54,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.white,
                size: 18,
              ),
              isLoading: authCtrl.isLoading.value,
              onPressed: authCtrl.login,
            ),
          ),
          const SizedBox(height: 20),

          // OR divider
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.divider)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'OR',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.divider)),
            ],
          ),
          const SizedBox(height: 18),

          // Social Login Buttons
          Row(
            children: [
              Expanded(
                child: _buildSocialButton(
                  label: 'Google',
                  iconWidget: const Icon(
                    Icons.g_mobiledata_rounded,
                    color: Colors.red,
                    size: 24,
                  ),
                  onTap: () => authCtrl.socialLogin('Google'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSocialButton(
                  label: 'Apple',
                  iconWidget: const Icon(
                    Icons.apple_rounded,
                    color: AppColors.black,
                    size: 20,
                  ),
                  onTap: () => authCtrl.socialLogin('Apple'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Footer: Don't have an account? Sign Up -> Redirects to Personal Details form
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.personalDetails),
            behavior: HitTestBehavior.opaque,
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.outfit(fontSize: 13.5),
                children: const [
                  TextSpan(
                    text: "Don't have an account? ",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  TextSpan(
                    text: 'Sign Up',
                    style: TextStyle(
                      color: AppColors.primaryMint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required String label,
    required Widget iconWidget,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E9F2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(width: 6),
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
      ),
    );
  }
}

// ==========================================
// 3D DUMBBELL MODEL VIEWER WIDGET (Native 3D Canvas)
// ==========================================
class _Dumbbell3DView extends StatelessWidget {
  final double size;

  const _Dumbbell3DView({required this.size});

  @override
  Widget build(BuildContext context) {
    return Dumbbell3DWidget(size: size, autoRotate: true, speed: 1.0);
  }
}

// ==========================================
// CIRCULAR STEP GAUGE WIDGET (splash-2.png)
// ==========================================
class _StepGaugeWidget extends StatelessWidget {
  const _StepGaugeWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 86,
      height: 86,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(64, 64),
            painter: _GaugeArcPainter(
              progress: 0.72,
              trackColor: const Color(0xFFE2F1ED),
              progressColor: AppColors.primaryMint,
              strokeWidth: 4.5,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.directions_walk_rounded,
                color: AppColors.primaryMint,
                size: 18,
              ),
              const SizedBox(height: 1),
              Text(
                '7,532',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              Text(
                'steps',
                style: GoogleFonts.outfit(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugeArcPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  _GaugeArcPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    const startAngle = 135 * 3.141592653589793 / 180;
    const totalSweep = 270 * 3.141592653589793 / 180;

    // Track arc
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep,
      false,
      trackPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugeArcPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

// ==========================================
// SWIPE TO EXPLORE WIDGET (Page 1 bottom)
// ==========================================
class _SwipeToExploreWidget extends StatefulWidget {
  final PageController pageController;
  final VoidCallback onSwipeComplete;

  const _SwipeToExploreWidget({
    required this.pageController,
    required this.onSwipeComplete,
  });

  @override
  State<_SwipeToExploreWidget> createState() => _SwipeToExploreWidgetState();
}

class _SwipeToExploreWidgetState extends State<_SwipeToExploreWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  double _dragProgress = 0.0;
  bool _isDragging = false;
  bool _hasTriggered = false;
  double _cachedMaxTravel = 200.0;

  static const double _pillHeight = 60.0;
  static const double _knobSize = 52.0;
  static const double _padding = 4.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    widget.pageController.addListener(_handlePageScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(AppAssets.bicepAnimation1), context);
    precacheImage(const AssetImage(AppAssets.bicepAnimation3), context);
  }

  void _handlePageScroll() {
    if (!mounted || _isDragging) return;
    if (widget.pageController.hasClients &&
        widget.pageController.page != null) {
      final page = widget.pageController.page!;
      if (page >= 0.0 && page <= 1.0) {
        setState(() {
          _dragProgress = page.clamp(0.0, 1.0);
          if (page == 0.0) {
            _hasTriggered = false;
          }
        });
      }
    }
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_handlePageScroll);
    _pulseController.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    _isDragging = true;
    setState(() {
      _dragProgress = (_dragProgress + details.primaryDelta! / _cachedMaxTravel)
          .clamp(0.0, 1.0);
      if (_dragProgress >= 0.88 && !_hasTriggered) {
        _hasTriggered = true;
        widget.onSwipeComplete();
      }
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    _isDragging = false;
    if (_dragProgress >= 0.45 && !_hasTriggered) {
      _hasTriggered = true;
      setState(() => _dragProgress = 1.0);
      widget.onSwipeComplete();
    } else if (!_hasTriggered) {
      setState(() => _dragProgress = 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReached = _dragProgress >= 0.82;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pillWidth = constraints.maxWidth;
        _cachedMaxTravel = (pillWidth - _knobSize - (_padding * 2)).clamp(
          100.0,
          500.0,
        );
        final knobOffset = _dragProgress * _cachedMaxTravel;

        return GestureDetector(
          onTap: widget.onSwipeComplete,
          onHorizontalDragUpdate: _onHorizontalDragUpdate,
          onHorizontalDragEnd: _onHorizontalDragEnd,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            height: _pillHeight,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(_pillHeight / 2),
              border: Border.all(color: const Color(0xFFE5E9F2), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Center "Explore" text with subtle guidance trail
                Opacity(
                  opacity: (1.0 - (_dragProgress * 1.8)).clamp(0.0, 1.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Explore',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.textSecondary.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                ),

                // Right target goal badge (illuminates when reached)
                Positioned(
                  right: _padding,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: _knobSize,
                    height: _knobSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isReached
                          ? AppColors.primaryMint
                          : const Color(0xFFF3F5FA),
                      border: Border.all(
                        color: isReached
                            ? AppColors.primaryMint
                            : const Color(0xFFE5E9F2),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      isReached
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      color: isReached
                          ? AppColors.black
                          : const Color(0xFFA5B0C4),
                      size: isReached ? 24 : 20,
                    ),
                  ),
                ),

                // Left animated knob: GIF 1 crossfades to GIF 3 near end of swipe
                Positioned(
                  left: _padding + knobOffset,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      final pulse = _pulseController.value;
                      // GIF 3 fades in between drag 0.75 and 0.95
                      final double gif3Opacity = _dragProgress < 0.75
                          ? 0.0
                          : _dragProgress < 0.95
                          ? ((_dragProgress - 0.75) / 0.20).clamp(0.0, 1.0)
                          : 1.0;

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer pulse ripple ring (micro animation at start)
                          if (_dragProgress < 0.2)
                            Transform.scale(
                              scale: 1.0 + (pulse * 0.28),
                              child: Container(
                                width: _knobSize,
                                height: _knobSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primaryMint.withValues(
                                      alpha: (1.0 - pulse) * 0.65,
                                    ),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),

                          // Solid knob container with seamless in-line bicep curl growth
                          Container(
                            width: _knobSize,
                            height: _knobSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFEFEBFD),
                              border: Border.all(
                                color: isReached
                                    ? AppColors.primaryMint
                                    : const Color(0xFF121417),
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      (isReached
                                              ? AppColors.primaryMint
                                              : Colors.black)
                                          .withValues(alpha: 0.22),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // GIF 1: small bicep — fades out near end
                                  Opacity(
                                    opacity: (1.0 - gif3Opacity).clamp(
                                      0.0,
                                      1.0,
                                    ),
                                    child: Image.asset(
                                      'assets/icon/app_icon.png',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  // GIF 3: large bicep — fades in near end
                                  if (gif3Opacity > 0.0)
                                    Opacity(
                                      opacity: gif3Opacity,
                                      child: Image.asset(
                                        'assets/animations/animation_done.png',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// _BicepSpritesheetPainter removed — replaced by GIF crossfade approach
// ignore: unused_element
class _BicepSpritesheetPainter extends CustomPainter {
  final ui.Image image;
  final double curlProgress;
  final double dragProgress;

  _BicepSpritesheetPainter({
    required this.image,
    required this.curlProgress,
    required this.dragProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const int totalFrames = 36;
    const double frameSize = 100.0;
    final int frameIndex = (curlProgress * totalFrames).floor() % totalFrames;
    final double srcX = frameIndex * frameSize;
    final Rect dstRect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Stage 1 holds for most of the swipe; Stage 3 only appears near the very end.
    // 0.00 .. 0.75: 100% Stage 1 (small bicep)
    // 0.75 .. 0.95: smooth smoothstep crossfade from Stage 1 -> Stage 3
    // 0.95 .. 1.00: 100% Stage 3 (large bicep)
    double w0;
    double w2;

    if (dragProgress < 0.75) {
      w0 = 1.0;
      w2 = 0.0;
    } else if (dragProgress < 0.75) {
      // Smooth ease-in-out crossfade over the last stretch
      final rawT = (dragProgress - 0.75) / 0.20;
      final t = rawT * rawT * (3.0 - 2.0 * rawT); // smoothstep
      w0 = 1.0 - t;
      w2 = t;
    } else {
      w0 = 0.0;
      w2 = 1.0;
    }

    final Paint paint = Paint()..filterQuality = FilterQuality.medium;

    if (w0 > 0.0) {
      final Rect src0 = Rect.fromLTWH(srcX, 0, frameSize, frameSize);
      paint.color = Color.fromRGBO(255, 255, 255, w0.clamp(0.0, 1.0));
      canvas.drawImageRect(image, src0, dstRect, paint);
    }
    if (w2 > 0.0) {
      final Rect src2 = Rect.fromLTWH(
        srcX,
        frameSize * 2,
        frameSize,
        frameSize,
      );
      paint.color = Color.fromRGBO(255, 255, 255, w2.clamp(0.0, 1.0));
      canvas.drawImageRect(image, src2, dstRect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BicepSpritesheetPainter oldDelegate) {
    return oldDelegate.curlProgress != curlProgress ||
        oldDelegate.dragProgress != dragProgress ||
        oldDelegate.image != image;
  }
}

// ==========================================
// BACKGROUND PAINTER (splash-1.png waves)
// ==========================================
class _SplashBackgroundPainter extends CustomPainter {
  const _SplashBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Top-right subtle mint glow
    final mintGlowPaint = Paint()
      ..color = const Color(0xFFE2F9F0).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.08),
      size.width * 0.35,
      mintGlowPaint,
    );

    // 2. Bottom lavender wave (rising on left)
    // Starts below card around 0.81 height, sweeps under and below carousel indicators to the bottom
    final lavenderPaint = Paint()
      ..color = const Color(0xFFEBE7FE).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final lavenderPath = Path()
      ..moveTo(0, size.height * 0.81)
      ..cubicTo(
        size.width * 0.16,
        size.height * 0.82,
        size.width * 0.30,
        size.height * 0.91,
        size.width * 0.48,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(lavenderPath, lavenderPaint);

    // 3. Bottom mint wave (rising on right)
    // Starts near center bottom, sweeps under and below carousel indicators to the right edge
    final mintBottomPaint = Paint()
      ..color = const Color(0xFFDFF8EF).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    final mintPath = Path()
      ..moveTo(size.width * 0.34, size.height)
      ..cubicTo(
        size.width * 0.58,
        size.height * 0.93,
        size.width * 0.78,
        size.height * 0.84,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(mintPath, mintBottomPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
