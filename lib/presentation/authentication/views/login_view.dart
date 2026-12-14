import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_primary_button.dart';
import '../../onboarding/widgets/dumbbell_3d_widget.dart';
import '../controllers/auth_controller.dart';

class LoginView extends StatefulWidget {
  final bool animate;

  const LoginView({super.key, this.animate = false});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    // Only animate if explicitly passed via widget or route argument
    final bool shouldAnimate =
        widget.animate || (Get.arguments is Map && Get.arguments['animate'] == true);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
      value: shouldAnimate ? 0.0 : 1.0,
    );

    if (shouldAnimate) {
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    return Scaffold(
      body: Container(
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
                  final headerToCardGap = math.max(10.0, cardTop - headerTop - 88.0);

                  if (t <= 0.40) {
                    // Phase 1: Rising from bottom to screen center in a vertical spiral
                    final p = (t / 0.40).clamp(0.0, 1.0);
                    final curved = Curves.easeOutCubic.transform(p);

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
                    currentCenterX = centerX;
                    currentCenterY = centerY;
                    currentRotation = 0.0;
                    currentScale = 1.0;
                  } else if (t <= 0.78) {
                    // Phase 3: Moves up into top-left corner, gradually reducing size
                    final p = ((t - 0.52) / 0.26).clamp(0.0, 1.0);
                    final curved = Curves.easeInOutCubic.transform(p);
                    currentCenterX = ui.lerpDouble(centerX, 58.0, curved)!;
                    currentCenterY = ui.lerpDouble(centerY, headerCenterY, curved)!;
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
                                padding: const EdgeInsets.symmetric(horizontal: 20),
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

class _Dumbbell3DView extends StatelessWidget {
  final double size;

  const _Dumbbell3DView({required this.size});

  @override
  Widget build(BuildContext context) {
    return Dumbbell3DWidget(size: size, autoRotate: true, speed: 1.0);
  }
}
