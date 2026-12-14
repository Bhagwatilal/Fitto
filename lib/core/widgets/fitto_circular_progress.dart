import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../../presentation/main/controllers/main_controller.dart';

class FittoCircularProgress extends StatefulWidget {
  final double percentage; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final Color progressColor;
  final List<Color>? gradientColors;
  final Color backgroundColor;
  final StrokeCap strokeCap;
  final Widget? centerWidget;
  final Widget Function(BuildContext context, double animatedValue, Widget? child)? builder;
  final Widget? child;
  final bool animate;
  final Duration duration;
  final Curve curve;
  final bool showGlow;
  final bool enablePulse;

  const FittoCircularProgress({
    super.key,
    required this.percentage,
    this.size = 72,
    this.strokeWidth = 7,
    this.progressColor = AppColors.primaryMint,
    this.gradientColors,
    this.backgroundColor = const Color(0xFFE8ECEF),
    this.strokeCap = StrokeCap.round,
    this.centerWidget,
    this.builder,
    this.child,
    this.animate = true,
    this.duration = const Duration(milliseconds: 1400),
    this.curve = Curves.easeOutCubic,
    this.showGlow = true,
    this.enablePulse = true,
  });

  @override
  State<FittoCircularProgress> createState() => _FittoCircularProgressState();
}

class _FittoCircularProgressState extends State<FittoCircularProgress>
    with TickerProviderStateMixin {
  late AnimationController _sweepController;
  late Animation<double> _sweepAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Worker? _tabWorker;

  @override
  void initState() {
    super.initState();

    _sweepController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _sweepAnimation = CurvedAnimation(
      parent: _sweepController,
      curve: widget.curve,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    );

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    if (widget.enablePulse) {
      _pulseController.repeat(reverse: true);
    }

    if (widget.animate) {
      // Wait until after the first frame is drawn AND give enough time for
      // any navigation transition to finish before sweeping.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) _sweepController.forward(from: 0.0);
        });
      });
    } else {
      _sweepController.value = 1.0;
    }

    // Replay animation when returning to Home tab
    if (Get.isRegistered<MainController>()) {
      _tabWorker = ever(Get.find<MainController>().currentIndex, (int index) {
        if (index == 0 && mounted && widget.animate) {
          _replay();
        }
      });
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    if (widget.animate) _replay();
  }

  @override
  void didUpdateWidget(FittoCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percentage != widget.percentage && widget.animate) {
      _replay();
    }
  }

  @override
  void dispose() {
    _tabWorker?.dispose();
    _sweepController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _replay() {
    if (mounted) _sweepController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final targetValue = widget.percentage.clamp(0.0, 1.0);

    return GestureDetector(
      onTap: _replay,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([_sweepAnimation, _pulseAnimation]),
        builder: (context, _) {
          final currentProgress =
              widget.animate ? targetValue * _sweepAnimation.value : targetValue;
          final pulseVal = widget.enablePulse ? _pulseAnimation.value : 0.0;

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _CircularProgressPainter(
                    progress: currentProgress,
                    strokeWidth: widget.strokeWidth,
                    backgroundColor: widget.backgroundColor,
                    progressColor: widget.progressColor,
                    gradientColors: widget.gradientColors,
                    strokeCap: widget.strokeCap,
                    pulseValue: pulseVal,
                    showGlow: widget.showGlow,
                  ),
                ),
                if (widget.builder != null)
                  widget.builder!(context, currentProgress, widget.child)
                else
                  ?widget.centerWidget,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color backgroundColor;
  final Color progressColor;
  final List<Color>? gradientColors;
  final StrokeCap strokeCap;
  final double pulseValue;
  final bool showGlow;

  _CircularProgressPainter({
    required this.progress,
    required this.strokeWidth,
    required this.backgroundColor,
    required this.progressColor,
    this.gradientColors,
    required this.strokeCap,
    required this.pulseValue,
    this.showGlow = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = strokeCap,
    );

    if (progress <= 0.001) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap;

    if (gradientColors != null && gradientColors!.length >= 2) {
      arcPaint.shader = SweepGradient(
        startAngle: 0.0,
        endAngle: sweepAngle,
        colors: gradientColors!,
        transform: const GradientRotation(startAngle),
      ).createShader(rect);
    } else {
      arcPaint.color = progressColor;
    }

    if (progress >= 0.999) {
      canvas.drawCircle(center, radius, arcPaint);
    } else {
      canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
    }

    // Glowing pulsing tip at arc head
    if (showGlow && progress > 0.02) {
      final endAngle = startAngle + sweepAngle;
      final tipX = center.dx + radius * math.cos(endAngle);
      final tipY = center.dy + radius * math.sin(endAngle);
      final tipCenter = Offset(tipX, tipY);

      final haloRadius = (strokeWidth / 2) + 2.0 + (3.0 * pulseValue);
      canvas.drawCircle(
        tipCenter,
        haloRadius,
        Paint()
          ..color = progressColor.withValues(alpha: 0.30 + (0.25 * pulseValue))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      canvas.drawCircle(
        tipCenter,
        strokeWidth / 3.2,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85 + (0.15 * pulseValue))
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter old) {
    return old.progress != progress ||
        old.pulseValue != pulseValue ||
        old.progressColor != progressColor ||
        old.backgroundColor != backgroundColor ||
        old.strokeWidth != strokeWidth;
  }
}
