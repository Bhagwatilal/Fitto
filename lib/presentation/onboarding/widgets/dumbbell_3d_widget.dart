import 'dart:math' as math;
import 'package:flutter/material.dart';

/// High-performance native 3D Dual Dumbbells widget rendered via Flutter Canvas.
/// Built to exactly match Reference Image 2:
/// - Single-piece molded soft-touch silicone body
/// - Upper head width = ~58% of length, lower base width = ~52% of length
/// - Thick ergonomic handle with seamless transitions
/// - Top surface button: Dark charcoal (#222224), circular, slightly recessed
/// - Bold, prominent debossed geometric 'F' logo on upper handle
/// - Dumbbell 1 (Front): Soft pastel lavender/lilac #CDACF6
/// - Dumbbell 2 (Back): Soft pastel mint/seafoam green #A0EBCB
/// - Smooth 3D orbital animation: both dumbbells rotate around each other
class Dumbbell3DWidget extends StatefulWidget {
  final double size;
  final bool autoRotate;
  final double speed;

  const Dumbbell3DWidget({
    super.key,
    required this.size,
    this.autoRotate = true,
    this.speed = 1.0,
  });

  @override
  State<Dumbbell3DWidget> createState() => _Dumbbell3DWidgetState();
}

class _Dumbbell3DWidgetState extends State<Dumbbell3DWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  double _panX = 0.0;
  double _panY = 0.0;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (5200 / widget.speed).round()),
    );
    if (widget.autoRotate) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant Dumbbell3DWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoRotate != oldWidget.autoRotate) {
      if (widget.autoRotate) {
        _spinController.repeat();
      } else {
        _spinController.stop();
      }
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _panX += details.delta.dx * 0.012;
          _panY += details.delta.dy * 0.012;
        });
      },
      child: AnimatedBuilder(
        animation: _spinController,
        builder: (context, child) {
          final angle = _spinController.value * 2.0 * math.pi;
          return CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _Dumbbells3DPainter(
              orbitAngle: angle,
              panX: _panX,
              panY: _panY,
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// 3D MATH & RENDERING ENGINE
// ─────────────────────────────────────────────────────────

class _Point3D {
  final double x;
  final double y;
  final double z;

  const _Point3D(this.x, this.y, this.z);

  _Point3D rotateX(double a) {
    final c = math.cos(a);
    final s = math.sin(a);
    return _Point3D(x, y * c - z * s, y * s + z * c);
  }

  _Point3D rotateY(double a) {
    final c = math.cos(a);
    final s = math.sin(a);
    return _Point3D(x * c + z * s, y, -x * s + z * c);
  }

  _Point3D rotateZ(double a) {
    final c = math.cos(a);
    final s = math.sin(a);
    return _Point3D(x * c - y * s, x * s + y * c, z);
  }

  _Point3D translate(double dx, double dy, double dz) {
    return _Point3D(x + dx, y + dy, z + dz);
  }

  _Point3D operator -(_Point3D o) => _Point3D(x - o.x, y - o.y, z - o.z);

  _Point3D cross(_Point3D o) =>
      _Point3D(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  double dot(_Point3D o) => x * o.x + y * o.y + z * o.z;

  double get length => math.sqrt(x * x + y * y + z * z);

  _Point3D normalized() {
    final l = length;
    if (l < 1e-6) return const _Point3D(0, 1, 0);
    return _Point3D(x / l, y / l, z / l);
  }
}

class _Poly3D {
  final List<_Point3D> points;
  final _Point3D normal;
  final Color baseColor;
  final double depth;
  final bool isButton;
  final bool isDebossed;
  final bool isDebossRim;

  _Poly3D({
    required this.points,
    required this.normal,
    required this.baseColor,
    required this.depth,
    this.isButton = false,
    this.isDebossed = false,
    this.isDebossRim = false,
  });
}

class _ProfileRing {
  final double y;
  final double radius;

  _ProfileRing(this.y, this.radius);
}

class _Dumbbells3DPainter extends CustomPainter {
  final double orbitAngle;
  final double panX;
  final double panY;

  _Dumbbells3DPainter({
    required this.orbitAngle,
    this.panX = 0.0,
    this.panY = 0.0,
  });

  // Soft Studio Key Light (from upper-left front)
  static final _Point3D _keyLightDir = const _Point3D(
    -0.45,
    0.65,
    -0.62,
  ).normalized();
  // Fill & Bounce Light (from lower-right)
  static final _Point3D _fillLightDir = const _Point3D(
    0.40,
    -0.10,
    -0.80,
  ).normalized();
  // Blinn-Phong Halfway Vector for soft matte satin sheen
  static final _Point3D _halfVec = const _Point3D(
    -0.25,
    0.45,
    -0.85,
  ).normalized();

  static const double _cameraDist = 3.6;

  // Exact target pastel colors calibrated for natural studio lighting
  static const Color _lavenderBase = Color(
    0xFFCDACF6,
  ); // Foreground: soft pastel lilac/lavender
  static const Color _mintBase = Color(
    0xFFA0EBCB,
  ); // Background: soft pastel mint/seafoam
  static const Color _darkButton = Color(
    0xFF222224,
  ); // Top Button: dark charcoal #222224

  @override
  void paint(Canvas canvas, Size size) {
    final polys = <_Poly3D>[];

    // ── Smooth 3D Orbit: Both dumbbells rotating around each other ──
    final cosO = math.cos(orbitAngle);
    final sinO = math.sin(orbitAngle);

    // Orbit ellipse around shared center in X-Z space
    // At orbitAngle = 0: Mint is back upper-left, Lavender is front lower-right
    const double rx = 0.085;
    const double rz = 0.170;
    const double cx = -0.015;
    const double cy = 0.015;
    const double cz = 0.010;

    // 3D Orbital Translations
    final mx = cx + (-rx * cosO - rz * sinO);
    final mz = cz + (-rx * sinO + rz * cosO);
    final my = cy + (0.105 * cosO);

    final lx = cx - (-rx * cosO - rz * sinO);
    final lz = cz - (-rx * sinO + rz * cosO);
    final ly = cy - (0.105 * cosO);

    // Dynamic 3D Rotations as they orbit around each other
    // Yaw turns with orbit so front faces and logos gracefully showcase
    final mRotY = 0.25 + orbitAngle + panX;
    final lRotY = -0.22 + orbitAngle + panX;

    // Pitch tilts forward when in front so the top face and button are prominent
    final mPitch = -0.50 - (0.07 * (mz < 0 ? 1.0 : -0.8)) + panY;
    final lPitch = -0.50 - (0.07 * (lz < 0 ? 1.0 : -0.8)) + panY;

    // Roll smoothly transitions: leaning left when on the left, crossing right when on the right
    final blendM = (cosO + 1.0) * 0.5; // 1 at 0, 0 at pi
    final mRotZ = (0.24 * blendM) + (-0.55 * (1.0 - blendM));
    final lRotZ = (-0.55 * blendM) + (0.24 * (1.0 - blendM));

    // ── 1. Mint-Green Dumbbell ──
    _generateDumbbellMesh(
      polys: polys,
      baseColor: _mintBase,
      transX: mx,
      transY: my,
      transZ: mz,
      rotX: mPitch,
      rotY: mRotY,
      rotZ: mRotZ,
      isMint: true,
    );

    // ── 2. Lavender Dumbbell ──
    _generateDumbbellMesh(
      polys: polys,
      baseColor: _lavenderBase,
      transX: lx,
      transY: ly,
      transZ: lz,
      rotX: lPitch,
      rotY: lRotY,
      rotZ: lRotZ,
      isMint: false,
    );

    // ── 3. Depth Sorting (Painter's Algorithm for True 3D Depth) ──
    polys.sort((a, b) => b.depth.compareTo(a.depth));

    // ── 4. Project and Render Polygons with Matte PBR Shading ──
    final centerOffset = Offset(size.width / 2, size.height / 2);
    final scale = size.width * 0.74;
    final paintFill = Paint()..style = PaintingStyle.fill;

    for (final poly in polys) {
      // Backface culling: camera is at -Z looking towards +Z
      if (poly.normal.z > 0.08) continue;

      final path = Path();
      for (int i = 0; i < poly.points.length; i++) {
        final p = poly.points[i];
        final projZ = _cameraDist + p.z;
        final factor = _cameraDist / (projZ <= 0.2 ? 0.2 : projZ);
        final sx = centerOffset.dx + (p.x * factor * scale);
        final sy =
            centerOffset.dy -
            (p.y * factor * scale); // Minus for Cartesian Y-up

        if (i == 0) {
          path.moveTo(sx, sy);
        } else {
          path.lineTo(sx, sy);
        }
      }
      path.close();

      if (poly.isButton) {
        final diff = poly.normal.dot(_keyLightDir).clamp(0.0, 1.0);
        final b = 0.85 + 0.15 * diff;
        paintFill.color = Color.fromARGB(
          255,
          (poly.baseColor.r * b * 255).round().clamp(0, 255),
          (poly.baseColor.g * b * 255).round().clamp(0, 255),
          (poly.baseColor.b * b * 255).round().clamp(0, 255),
        );
      } else if (poly.isDebossed || poly.isDebossRim) {
        // High-contrast, crystal-clear debossed 'F' logo rendering
        final diffKey = poly.normal.dot(_keyLightDir).clamp(0.0, 1.0);
        final ambient = poly.isDebossRim ? 0.90 : 0.70;
        final totalDiffuse = (ambient + 0.20 * diffKey).clamp(0.0, 1.0);

        final baseColor = poly.baseColor;
        final r = (baseColor.r * totalDiffuse * 255).round().clamp(0, 255);
        final g = (baseColor.g * totalDiffuse * 255).round().clamp(0, 255);
        final b = (baseColor.b * totalDiffuse * 255).round().clamp(0, 255);

        paintFill.color = Color.fromARGB(255, r, g, b);
      } else {
        final diffKey = poly.normal.dot(_keyLightDir).clamp(0.0, 1.0);
        final diffFill = poly.normal.dot(_fillLightDir).clamp(0.0, 1.0);

        const ambient = 0.74;
        final totalDiffuse = (ambient + 0.22 * diffKey + 0.08 * diffFill).clamp(
          0.0,
          1.0,
        );

        final specDot = poly.normal.dot(_halfVec).clamp(0.0, 1.0);
        final sheen = (math.pow(specDot, 10.0) * 24).round();

        final baseColor = poly.baseColor;
        final r = ((baseColor.r * totalDiffuse * 255) + sheen).round().clamp(
          0,
          255,
        );
        final g = ((baseColor.g * totalDiffuse * 255) + sheen).round().clamp(
          0,
          255,
        );
        final b = ((baseColor.b * totalDiffuse * 255) + sheen).round().clamp(
          0,
          255,
        );

        paintFill.color = Color.fromARGB(255, r, g, b);
      }

      canvas.drawPath(path, paintFill);
    }
  }

  void _generateDumbbellMesh({
    required List<_Poly3D> polys,
    required Color baseColor,
    required double transX,
    required double transY,
    required double transZ,
    required double rotX,
    required double rotY,
    required double rotZ,
    required bool isMint,
  }) {
    const segments = 48;

    _Point3D transformVertex(double lx, double ly, double lz) {
      var p = _Point3D(lx, ly, lz);
      p = p.rotateY(rotY);
      p = p.rotateX(rotX);
      p = p.rotateZ(rotZ);
      return p.translate(transX, transY, transZ);
    }

    // ── Profile Rings along Y axis (Proportions matching Reference Image 2) ──
    final profile = <_ProfileRing>[
      // Top flat/crowned face
      _ProfileRing(0.500, 0.046), // Button rim
      _ProfileRing(0.498, 0.088),
      _ProfileRing(0.494, 0.138),
      _ProfileRing(0.485, 0.178),
      // Upper head dome curvature
      _ProfileRing(0.468, 0.212),
      _ProfileRing(0.438, 0.230),
      _ProfileRing(0.395, 0.234),
      // Upper head cylindrical body
      _ProfileRing(0.335, 0.234),
      _ProfileRing(0.275, 0.232),
      // Upper shoulder transition to handle
      _ProfileRing(0.225, 0.208),
      _ProfileRing(0.185, 0.174),
      _ProfileRing(0.150, 0.152),
      // Ergonomic handle
      _ProfileRing(0.080, 0.147),
      _ProfileRing(0.000, 0.144),
      _ProfileRing(-0.080, 0.147),
      _ProfileRing(-0.150, 0.152),
      // Lower shoulder transition
      _ProfileRing(-0.185, 0.172),
      _ProfileRing(-0.225, 0.202),
      // Lower head cylindrical body
      _ProfileRing(-0.275, 0.226),
      _ProfileRing(-0.345, 0.226),
      // Lower base outer dome
      _ProfileRing(-0.415, 0.218),
      _ProfileRing(-0.458, 0.192),
      _ProfileRing(-0.486, 0.142),
      _ProfileRing(-0.500, 0.060),
    ];

    // Generate transformed 3D ring vertices
    final rings = <List<_Point3D>>[];
    for (final ring in profile) {
      final ringPts = <_Point3D>[];
      for (int s = 0; s < segments; s++) {
        final th = 2.0 * math.pi * s / segments;
        final lx = ring.radius * math.cos(th);
        final lz = ring.radius * math.sin(th);
        final ly = ring.y;
        ringPts.add(transformVertex(lx, ly, lz));
      }
      rings.add(ringPts);
    }

    // ── 1. Top Button (Dark Charcoal #222224) ──
    const btnRadius = 0.046;
    final btnCenter = transformVertex(0, 0.502, 0);
    final btnInnerRing = <_Point3D>[];

    for (int s = 0; s < segments; s++) {
      final th = 2.0 * math.pi * s / segments;
      btnInnerRing.add(
        transformVertex(
          btnRadius * math.cos(th),
          0.502,
          btnRadius * math.sin(th),
        ),
      );
    }

    for (int s = 0; s < segments; s++) {
      final nextS = (s + 1) % segments;
      final p0 = btnCenter;
      final p1 = btnInnerRing[s];
      final p2 = btnInnerRing[nextS];
      final norm = (p2 - p0).cross(p1 - p0).normalized();
      final depth = (p0.z + p1.z + p2.z) / 3;
      polys.add(
        _Poly3D(
          points: [p0, p1, p2],
          normal: norm,
          baseColor: _darkButton,
          depth: depth - 0.003,
          isButton: true,
        ),
      );
    }

    // ── 2. Dumbbell Body Surface ──
    for (int r = 0; r < profile.length - 1; r++) {
      final r1 = rings[r];
      final r2 = rings[r + 1];

      for (int s = 0; s < segments; s++) {
        final nextS = (s + 1) % segments;
        final p0 = r1[s];
        final p1 = r1[nextS];
        final p2 = r2[nextS];
        final p3 = r2[s];

        final norm = (p1 - p0).cross(p3 - p0).normalized();
        final depth = (p0.z + p1.z + p2.z + p3.z) / 4;

        polys.add(
          _Poly3D(
            points: [p0, p1, p2, p3],
            normal: norm,
            baseColor: baseColor,
            depth: depth,
          ),
        );
      }
    }

    // ── 3. Bottom Base Center Cap ──
    final botCenter = transformVertex(0, -0.501, 0);
    final lastRing = rings[rings.length - 1];
    for (int s = 0; s < segments; s++) {
      final nextS = (s + 1) % segments;
      final p0 = botCenter;
      final p1 = lastRing[s];
      final p2 = lastRing[nextS];
      final norm = (p1 - p0).cross(p2 - p0).normalized();
      final depth = (p0.z + p1.z + p2.z) / 3;
      polys.add(
        _Poly3D(
          points: [p0, p1, p2],
          normal: norm,
          baseColor: baseColor,
          depth: depth,
        ),
      );
    }

    // ── 4. Bold Debossed 'F' Logo on Upper Handle Surface ──
    _addBoldFLogoMesh(
      polys: polys,
      baseColor: baseColor,
      transformVertex: transformVertex,
      rHandle: 0.148,
      isMint: isMint,
    );
  }

  void _addBoldFLogoMesh({
    required List<_Poly3D> polys,
    required Color baseColor,
    required _Point3D Function(double, double, double) transformVertex,
    required double rHandle,
    required bool isMint,
  }) {
    // Rich, high-contrast debossed molded groove colors
    // In Reference Image 2:
    // Lavender 'F' has deep plum-purple inner floor (#7C4EB2) & shadow (#5C368E)
    // Mint 'F' has deep spruce-teal inner floor (#468A6E) & shadow (#326952)
    final Color grooveCoreColor = isMint
        ? const Color(0xFF428669)
        : const Color(0xFF7A4EB2);

    final Color grooveShadowColor = isMint
        ? const Color(0xFF2E634D)
        : const Color(0xFF58338C);

    // Bright illuminated rim catching the studio key light along bottom & right edges
    final Color grooveRimColor = isMint
        ? const Color(0xFFE8FFF4)
        : const Color(0xFFF9F2FF);

    void addCylinderQuad({
      required double u1,
      required double y1,
      required double u2,
      required double y2,
      required Color color,
      double depthBias = 0.008,
      bool isRim = false,
    }) {
      final th1 = u1 / rHandle;
      final th2 = u2 / rHandle;
      const rOffset = 0.003; // Comfortably clears the cylindrical body
      final r = rHandle + rOffset;

      // Facing local camera side (-Z)
      final p0 = transformVertex(r * math.sin(th1), y1, -r * math.cos(th1));
      final p1 = transformVertex(r * math.sin(th2), y1, -r * math.cos(th2));
      final p2 = transformVertex(r * math.sin(th2), y2, -r * math.cos(th2));
      final p3 = transformVertex(r * math.sin(th1), y2, -r * math.cos(th1));

      // Winding order p3 -> p0 -> p1 produces outward normal towards camera
      final norm = (p3 - p0).cross(p1 - p0).normalized();
      final depth = (p0.z + p1.z + p2.z + p3.z) / 4 - depthBias;

      polys.add(
        _Poly3D(
          points: [p0, p1, p2, p3],
          normal: norm,
          baseColor: color,
          depth: depth,
          isDebossed: !isRim,
          isDebossRim: isRim,
        ),
      );
    }

    // ── BOLD, PROMINENT GEOMETRIC 'F' (Height: 0.135, Width: 0.090) ──
    // 1. Vertical Stem (Main bar: u from -0.038 to -0.012, y from 0.045 to 0.180)
    // Deep groove inner floor
    addCylinderQuad(
      u1: -0.038,
      y1: 0.045,
      u2: -0.012,
      y2: 0.180,
      color: grooveCoreColor,
    );
    // Inner wall shadow (left edge)
    addCylinderQuad(
      u1: -0.038,
      y1: 0.045,
      u2: -0.030,
      y2: 0.180,
      color: grooveShadowColor,
      depthBias: 0.009,
    );
    // Bottom tactile highlight catch
    addCylinderQuad(
      u1: -0.038,
      y1: 0.038,
      u2: -0.012,
      y2: 0.045,
      color: grooveRimColor,
      depthBias: 0.010,
      isRim: true,
    );

    // 2. Top Horizontal Arm (u from -0.012 to 0.052, y from 0.146 to 0.180)
    // Deep groove inner floor
    addCylinderQuad(
      u1: -0.012,
      y1: 0.146,
      u2: 0.052,
      y2: 0.180,
      color: grooveCoreColor,
    );
    // Inner wall shadow (top edge)
    addCylinderQuad(
      u1: -0.012,
      y1: 0.170,
      u2: 0.052,
      y2: 0.180,
      color: grooveShadowColor,
      depthBias: 0.009,
    );
    // Lower edge tactile highlight catch
    addCylinderQuad(
      u1: -0.012,
      y1: 0.139,
      u2: 0.054,
      y2: 0.146,
      color: grooveRimColor,
      depthBias: 0.010,
      isRim: true,
    );
    // Right cap tactile highlight catch
    addCylinderQuad(
      u1: 0.052,
      y1: 0.146,
      u2: 0.058,
      y2: 0.180,
      color: grooveRimColor,
      depthBias: 0.010,
      isRim: true,
    );

    // 3. Middle Horizontal Arm (u from -0.012 to 0.036, y from 0.090 to 0.118)
    // Deep groove inner floor
    addCylinderQuad(
      u1: -0.012,
      y1: 0.090,
      u2: 0.036,
      y2: 0.118,
      color: grooveCoreColor,
    );
    // Inner wall shadow (top edge)
    addCylinderQuad(
      u1: -0.012,
      y1: 0.110,
      u2: 0.036,
      y2: 0.118,
      color: grooveShadowColor,
      depthBias: 0.009,
    );
    // Lower edge tactile highlight catch
    addCylinderQuad(
      u1: -0.012,
      y1: 0.083,
      u2: 0.038,
      y2: 0.090,
      color: grooveRimColor,
      depthBias: 0.010,
      isRim: true,
    );
    // Right cap tactile highlight catch
    addCylinderQuad(
      u1: 0.036,
      y1: 0.090,
      u2: 0.042,
      y2: 0.118,
      color: grooveRimColor,
      depthBias: 0.010,
      isRim: true,
    );
  }

  @override
  bool shouldRepaint(covariant _Dumbbells3DPainter oldDelegate) {
    return oldDelegate.orbitAngle != orbitAngle ||
        oldDelegate.panX != panX ||
        oldDelegate.panY != panY;
  }
}
