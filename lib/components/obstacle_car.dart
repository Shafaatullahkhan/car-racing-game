import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/game_config.dart';

class ObstacleCar extends PositionComponent {
  final Color color;
  double worldSpeed;
  bool isOffScreen = false;

  static final List<Color> _colors = [
    const Color(0xFF8E24AA), // Deep Purple
    const Color(0xFF00ACC1), // Cyan
    const Color(0xFF43A047), // Green
    const Color(0xFFF4511E), // Deep Orange
    const Color(0xFF3949AB), // Indigo
    const Color(0xFFE53935), // Red
    const Color(0xFFFDD835), // Yellow
    const Color(0xFF8D6E63), // Brown
  ];

  static Color randomColor() => _colors[Random().nextInt(_colors.length)];

  ObstacleCar({required double laneY, required this.worldSpeed})
      : color = randomColor(),
        super(
          size: Vector2(GameConfig.obstacleWidth, GameConfig.obstacleHeight),
          anchor: Anchor.center,
        ) {
    position = Vector2(700, laneY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= worldSpeed * dt;
    if (position.x < -100) {
      isOffScreen = true;
    }
  }

  @override
  void render(Canvas canvas) {
    _drawObstacleCar(canvas);
  }

  void _drawObstacleCar(Canvas canvas) {
    const w = GameConfig.carWidth;
    const h = GameConfig.carHeight;

    final darkColor = HSLColor.fromColor(color)
        .withLightness((HSLColor.fromColor(color).lightness - 0.2).clamp(0.0, 1.0))
        .toColor();
    final lighterColor = HSLColor.fromColor(color)
        .withLightness((HSLColor.fromColor(color).lightness + 0.15).clamp(0.0, 1.0))
        .toColor();

    // ── Ground shadow ─────────────────────────────────────────────────────────
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(4, h * 0.55), width: w * 1.05, height: h * 0.22),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    // ── Main body with sleek aerodynamic profile ──────────────────────────────
    final bodyRect = Rect.fromCenter(center: Offset.zero, width: w * 0.95, height: h * 0.95);
    
    final bodyPath = Path()
      ..moveTo(-w * 0.45, h * 0.3) // Rear corner
      ..lineTo(-w * 0.5, h * 0.15) // Rear center bumper
      ..lineTo(-w * 0.5, -h * 0.15)
      ..lineTo(-w * 0.45, -h * 0.3)
      ..quadraticBezierTo(-w * 0.2, -h * 0.45, 0, -h * 0.4) // Side skirts
      ..quadraticBezierTo(w * 0.2, -h * 0.4, w * 0.35, -h * 0.3) // Front fenders
      ..lineTo(w * 0.48, -h * 0.15) // Front nose edge
      ..lineTo(w * 0.52, 0) // Front sharp splitter tip
      ..lineTo(w * 0.48, h * 0.15)
      ..lineTo(w * 0.35, h * 0.3)
      ..quadraticBezierTo(w * 0.2, h * 0.4, 0, h * 0.4)
      ..quadraticBezierTo(-w * 0.2, h * 0.45, -w * 0.45, h * 0.3)
      ..close();

    final bodyGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [lighterColor, color, darkColor],
      stops: const [0.0, 0.4, 1.0],
    ).createShader(bodyRect);

    canvas.drawPath(bodyPath, Paint()..shader = bodyGrad);

    // Body metallic highlight
    final glossPath = Path()
      ..moveTo(-w * 0.35, -h * 0.2)
      ..quadraticBezierTo(0, -h * 0.35, w * 0.35, -h * 0.2)
      ..lineTo(w * 0.25, -h * 0.05)
      ..quadraticBezierTo(0, -h * 0.2, -w * 0.25, -h * 0.05)
      ..close();
      
    canvas.drawPath(
      glossPath,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    // ── Roof / cabin (Tinted Black Glass) ─────────────────────────────────────
    final roofPath = Path()
      ..moveTo(-w * 0.1, 0)
      ..lineTo(-w * 0.05, -h * 0.25) // Rear window pillar
      ..quadraticBezierTo(w * 0.15, -h * 0.3, w * 0.25, -h * 0.25) // Side window curve
      ..lineTo(w * 0.35, -h * 0.1) // Front windshield pillar
      ..quadraticBezierTo(w * 0.4, 0, w * 0.35, h * 0.1)
      ..lineTo(w * 0.25, h * 0.25)
      ..quadraticBezierTo(w * 0.15, h * 0.3, -w * 0.05, h * 0.25)
      ..lineTo(-w * 0.1, 0);

    final roofGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF263238).withValues(alpha: 0.95), // Dark blue-grey glass
        const Color(0xFF111111).withValues(alpha: 0.95),
      ],
    ).createShader(bodyRect);
    
    canvas.drawPath(roofPath, Paint()..shader = roofGrad);

    // Subtle cabin border highlight
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    
    // Windshield glare
    canvas.drawLine(
      Offset(w * 0.15, -h * 0.25),
      Offset(w * 0.35, -h * 0.1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // ── High-Tech LED Headlights ──────────────────────────────────────────────
    final hlGlow = Paint()
      ..color = const Color(0xFFE0F7FA).withValues(alpha: 0.5);
    final hlSolid = Paint()..color = Colors.white;

    final topHl = Path()
      ..moveTo(w * 0.35, -h * 0.35)
      ..lineTo(w * 0.48, -h * 0.22)
      ..lineTo(w * 0.4, -h * 0.18)
      ..lineTo(w * 0.32, -h * 0.28)
      ..close();

    final botHl = Path()
      ..moveTo(w * 0.35, h * 0.35)
      ..lineTo(w * 0.48, h * 0.22)
      ..lineTo(w * 0.4, h * 0.18)
      ..lineTo(w * 0.32, h * 0.28)
      ..close();

    canvas.drawPath(topHl, hlGlow);
    canvas.drawPath(topHl, hlSolid);
    canvas.drawPath(botHl, hlGlow);
    canvas.drawPath(botHl, hlSolid);

    // ── Aggressive Tail lights ────────────────────────────────────────────────
    final tailGlow = Paint()
      ..color = const Color(0xFFFF1744).withValues(alpha: 0.5);
    final tailSolid = Paint()..color = const Color(0xFFFF8A80);

    final topTail = RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.48, -h * 0.38, w * 0.06, h * 0.16), const Radius.circular(2));
    final botTail = RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.48, h * 0.22, w * 0.06, h * 0.16), const Radius.circular(2));

    canvas.drawRRect(topTail, tailGlow);
    canvas.drawRRect(topTail, tailSolid);
    canvas.drawRRect(botTail, tailGlow);
    canvas.drawRRect(botTail, tailSolid);

    // ── Front Grille (Sporty Mesh look) ───────────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(w * 0.45, -h * 0.18, w * 0.06, h * 0.36),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF1A1A1A),
    );

    // Patterned Racing Stripe / Decal
    canvas.drawRect(
      Rect.fromLTWH(-w * 0.45, -h * 0.05, w * 0.85, h * 0.1),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    canvas.drawRect(
      Rect.fromLTWH(-w * 0.45, -h * 0.02, w * 0.85, h * 0.04),
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );

    // ── Wheels ────────────────────────────────────────────────────────────────
    _wheel(canvas, const Offset(w * 0.28, -h * 0.5));
    _wheel(canvas, const Offset(w * 0.28, h * 0.5));
    _wheel(canvas, const Offset(-w * 0.28, -h * 0.5));
    _wheel(canvas, const Offset(-w * 0.28, h * 0.5));
  }

  void _wheel(Canvas canvas, Offset c) {
    // Tire
    canvas.drawCircle(c, 12, Paint()..color = const Color(0xFF111111));
    // Rim Edge
    canvas.drawCircle(c, 11, Paint()..color = const Color(0xFF262626)..style = PaintingStyle.stroke..strokeWidth = 1.5);
    // Metallic Rim Center
    canvas.drawCircle(c, 8, Paint()..color = const Color(0xFF424242));
    // Brake Caliper
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 5.5),
      -0.5, 1.5, false,
      Paint()
        ..color = Colors.redAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // Modern Dual-Spokes
    final sp = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 1.5;
    for (int i = 0; i < 6; i++) {
      final a = i * 3.14159 * 2 / 6;
      canvas.drawLine(c, Offset(c.dx + 7.5 * cos(a), c.dy + 7.5 * sin(a)), sp);
    }
    // Deep center hub
    canvas.drawCircle(c, 2.5, Paint()..color = const Color(0xFF000000));
    canvas.drawCircle(c, 1, Paint()..color = Colors.blueGrey);
  }

  Rect get hitbox => Rect.fromCenter(
        center: Offset(position.x, position.y),
        width: GameConfig.obstacleWidth * 0.85,
        height: GameConfig.obstacleHeight * 0.75,
      );
}
