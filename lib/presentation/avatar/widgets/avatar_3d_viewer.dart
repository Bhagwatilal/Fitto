import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/src/core/modules/model_viewer/model_viewer.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';

class Avatar3DViewer extends StatefulWidget {
  final bool isMale;
  final String glbModelPath;
  final String baseModelImage;
  final AvatarItemEntity? equippedTop;
  final AvatarItemEntity? equippedBottom;
  final AvatarItemEntity? equippedShoes;
  final List<AvatarItemEntity> equippedAccessories;
  final double height;

  const Avatar3DViewer({
    super.key,
    required this.isMale,
    required this.glbModelPath,
    required this.baseModelImage,
    this.equippedTop,
    this.equippedBottom,
    this.equippedShoes,
    this.equippedAccessories = const [],
    this.height = 390,
  });

  @override
  State<Avatar3DViewer> createState() => _Avatar3DViewerState();
}

class _Avatar3DViewerState extends State<Avatar3DViewer>
    with SingleTickerProviderStateMixin {
  double _rotationAngle = 0.0;
  bool _isGlbLoading = true;
  String? _glbError;
  InAppWebViewController? _webViewController;
  bool _userHasInteracted = false;

  // Gentle breathing float animation for the pedestal turntable
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Guaranteed dismiss of loading overlay once model is ready
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted && _isGlbLoading) {
        setState(() {
          _isGlbLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  void _onBaseDragUpdate(DragUpdateDetails details) {
    _userHasInteracted = true;
    _rotationAngle += details.delta.dx * 0.015;
    final deg = _rotationAngle * 180 / math.pi;
    _webViewController?.evaluateJavascript(
      source: "(() => { const mv = document.getElementById('fitto_avatar_viewer'); if (mv) { mv.cameraOrbit = '${deg}deg 76deg 105%'; } })();",
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Stable 3D Turntable Base flush under the avatar's shoes
          Positioned(
            bottom: 22,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: _onBaseDragUpdate,
              child: AnimatedBuilder(
                animation: _floatAnimation,
                builder: (context, _) {
                  return _buildTurntableBase();
                },
              ),
            ),
          ),

          // 2. Official 3D GLB Model Viewer (Locked vertical pitch at 76°, full horizontal 360° drag)
          Positioned.fill(
            child: _build3DGlbViewer(),
          ),

          // 3. Subtle rotation hint pill (fades out after user first rotates)
          if (!_userHasInteracted && _rotationAngle.abs() < 0.1)
            Positioned(
              bottom: 4,
              child: _buildRotationHint(),
            ),
        ],
      ),
    );
  }

  /// 3D Turntable Base on the floor plane with dynamic surface rotation & floating elevation
  Widget _buildTurntableBase() {
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..setTranslationRaw(0.0, _floatAnimation.value, 0.0)
      ..rotateX(0.06); // Slight isometric forward pitch to reveal top surface & rim

    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      child: CustomPaint(
        size: const Size(248, 64),
        painter: _TurntablePainter(rotationAngle: _rotationAngle),
      ),
    );
  }

  Widget _buildRotationHint() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryMint.withValues(alpha: 0.55),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.rotate_right_rounded,
            size: 15,
            color: AppColors.primaryMintDark,
          ),
          const SizedBox(width: 5),
          Text(
            '360° Drag to rotate',
            style: GoogleFonts.outfit(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _build3DGlbViewer() {
    const jsSync = '''
      (function() {
        function hookCamera() {
          var mv = document.getElementById("fitto_avatar_viewer");
          if (!mv) {
            setTimeout(hookCamera, 80);
            return;
          }
          mv.addEventListener('load', function() {
            try {
              if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                window.flutter_inappwebview.callHandler('onModelLoaded');
              }
            } catch(err) {}
          });
          var lastReport = 0;
          mv.addEventListener('camera-change', function(e) {
            var now = Date.now();
            if (now - lastReport < 20) return;
            lastReport = now;
            try {
              if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                var orbit = mv.getCameraOrbit();
                if (orbit && typeof orbit.theta === 'number') {
                  window.flutter_inappwebview.callHandler('onCameraChange', orbit.theta);
                }
              }
            } catch(err) {}
          });
        }
        if (document.readyState === 'loading') {
          document.addEventListener('DOMContentLoaded', hookCamera);
        } else {
          hookCamera();
        }
        setTimeout(hookCamera, 300);
        setTimeout(hookCamera, 1000);
      })();
    ''';

    return Stack(
      children: [
        Positioned.fill(
          child: ModelViewer(
            id: 'fitto_avatar_viewer',
            src: widget.glbModelPath,
            backgroundColor: Colors.transparent,
            cameraControls: true,
            disablePan: true,
            disableZoom: true,
            cameraOrbit: '0deg 76deg 105%',
            minCameraOrbit: 'auto 76deg auto',
            maxCameraOrbit: 'auto 76deg auto',
            interactionPrompt: InteractionPrompt.none,
            shadowIntensity: 0.0,
            relatedJs: jsSync,
            onProgress: (progress) {
              if (progress >= 1.0 && mounted && _isGlbLoading) {
                setState(() {
                  _isGlbLoading = false;
                  _glbError = null;
                });
              }
            },
            onWebViewCreated: (InAppWebViewController controller) {
              _webViewController = controller;
              controller.addJavaScriptHandler(
                handlerName: 'onModelLoaded',
                callback: (args) {
                  if (mounted) {
                    setState(() {
                      _isGlbLoading = false;
                      _glbError = null;
                    });
                  }
                },
              );
              controller.addJavaScriptHandler(
                handlerName: 'onCameraChange',
                callback: (args) {
                  if (args.isNotEmpty) {
                    final theta = double.tryParse(args[0].toString());
                    if (theta != null && mounted) {
                      setState(() {
                        _rotationAngle = theta;
                        _userHasInteracted = true;
                      });
                    }
                  }
                },
              );
            },
            onLoad: (_) {
              if (mounted) {
                setState(() {
                  _isGlbLoading = false;
                  _glbError = null;
                });
              }
            },
            onError: (err) {
              if (mounted) {
                setState(() {
                  _isGlbLoading = false;
                  _glbError = err;
                });
              }
            },
          ),
        ),

        if (_isGlbLoading)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _isGlbLoading ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.8),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: AppColors.primaryMint,
                          strokeWidth: 2.5,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Loading 3D Model...',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        if (_glbError != null)
          Positioned.fill(
            child: Container(
              color: Colors.white.withValues(alpha: 0.9),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.coral, size: 28),
                    const SizedBox(height: 6),
                    Text(
                      'Unable to load 3D model',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Custom painter for the 3D turntable platform with circular rotating accents
class _TurntablePainter extends CustomPainter {
  final double rotationAngle;

  _TurntablePainter({required this.rotationAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 - 2;

    const rxOuter = 118.0;
    const ryOuter = 26.0;
    const rimHeight = 12.0;

    // 1. Soft ambient ground glow shadow on the floor
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.32),
          const Color(0xFF34D399).withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCenter(
        center: Offset(cx, cy + rimHeight + 2),
        width: rxOuter * 2.3,
        height: ryOuter * 2.4,
      ));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + rimHeight + 2),
        width: rxOuter * 2.2,
        height: ryOuter * 2.2,
      ),
      glowPaint,
    );

    // 2. 3D Cylindrical rim / side bevel with dynamic lighting based on rotation
    final rimPath = Path();
    rimPath.moveTo(cx - rxOuter, cy);
    rimPath.quadraticBezierTo(cx, cy + ryOuter, cx + rxOuter, cy);
    rimPath.lineTo(cx + rxOuter, cy + rimHeight);
    rimPath.quadraticBezierTo(cx, cy + ryOuter + rimHeight, cx - rxOuter, cy + rimHeight);
    rimPath.close();

    // Shift the rim highlight slightly as the model rotates
    final highlightAlignment = Alignment(math.sin(rotationAngle) * 0.5, 0.0);
    final rimPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft + highlightAlignment,
        end: Alignment.bottomRight,
        colors: const [
          Color(0xFF86EFAC), // Luminous mint
          Color(0xFF34D399),
          Color(0xFF059669), // Deeper bottom bevel
        ],
      ).createShader(Rect.fromCenter(
        center: Offset(cx, cy + rimHeight / 2),
        width: rxOuter * 2,
        height: rimHeight * 2,
      ));
    canvas.drawPath(rimPath, rimPaint);

    // Subtle dark stroke on the rim bottom
    final rimBorderPaint = Paint()
      ..color = const Color(0xFF047857).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(rimPath, rimBorderPaint);

    // 3. Top turntable surface disc (ALWAYS a clean horizontal oval under the shoes)
    final topRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: rxOuter * 2,
      height: ryOuter * 2,
    );

    final topSurfacePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF0FDF8), // Luminous pale mint surface
          Color(0xFFD1F4E6),
          Color(0xFFA7F3D0),
        ],
      ).createShader(topRect);
    canvas.drawOval(topRect, topSurfacePaint);

    // Glowing cyan neon perimeter ring
    final neonBorderPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawOval(topRect, neonBorderPaint);

    // Inner concentric guide track
    const rxInner = rxOuter * 0.78;
    const ryInner = ryOuter * 0.78;
    final innerRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: rxInner * 2,
      height: ryInner * 2,
    );
    final innerTrackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawOval(innerRect, innerTrackPaint);

    // 4. Rotating LED indicator dots that orbit along the inner track
    const numNotches = 8;
    final notchPaint = Paint()
      ..color = const Color(0xFF047857)
      ..style = PaintingStyle.fill;

    final notchGlowPaint = Paint()
      ..color = const Color(0xFF34D399).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < numNotches; i++) {
      final angle = rotationAngle + (i * (2 * math.pi / numNotches));
      final x = cx + rxInner * math.cos(angle);
      final y = cy + ryInner * math.sin(angle);

      // Glowing dot
      canvas.drawCircle(Offset(x, y), 2.8, notchGlowPaint);
      canvas.drawCircle(Offset(x, y), 1.6, notchPaint);
    }

    // 5. Radial tick marks along the perimeter track
    const numTicks = 16;
    final tickPaint = Paint()
      ..color = const Color(0xFF10B981).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < numTicks; i++) {
      final angle = rotationAngle + (i * (2 * math.pi / numTicks));
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);

      final x1 = cx + (rxInner - 2) * cosA;
      final y1 = cy + (ryInner - 2) * sinA;
      final x2 = cx + (rxInner + 3) * cosA;
      final y2 = cy + (ryInner + 3) * sinA;

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), tickPaint);
    }

    // 6. Iridescent reflection highlight that orbits circularly with the swipe
    final lightAngle = rotationAngle + math.pi / 4;
    final lightX = cx + (rxOuter * 0.5) * math.cos(lightAngle);
    final lightY = cy + (ryOuter * 0.5) * math.sin(lightAngle);

    final reflectionPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.75),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(lightX, lightY), radius: 22));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(lightX, lightY),
        width: 36,
        height: 14,
      ),
      reflectionPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TurntablePainter oldDelegate) {
    return oldDelegate.rotationAngle != rotationAngle;
  }
}
