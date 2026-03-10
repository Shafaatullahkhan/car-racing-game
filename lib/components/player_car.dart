import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/game_config.dart';

class PlayerCar extends PositionComponent {
  CarSkin skin;

  // State
  bool isTurbo = false;
  bool isShielded = false;
  bool isCrashed = false;
  double crashTimer = 0;
  double turboTimer = 0;
  double _wobble = 0;
  double _exhaustTimer = 0;

  // Lane tracking
  int currentLane = 1; // 0=top, 1=mid, 2=bottom
  double targetY = GameConfig.laneY2;
  bool isChangingLane = false;
  static const double laneChangeSpeed = 600.0;

  static const List<double> laneYs = [
    GameConfig.laneY1,
    GameConfig.laneY2,
    GameConfig.laneY3,
  ];

  // Exhaust particles
  final List<_ExhaustParticle> _exhausts = [];
  final Random _rng = Random();

  PlayerCar({required this.skin})
      : super(
          size: Vector2(GameConfig.carWidth, GameConfig.carHeight),
          anchor: Anchor.center,
        );

  @override
  void onMount() {
    position = Vector2(GameConfig.carX, GameConfig.laneY2);
    targetY = GameConfig.laneY2;
  }

  // ── Lane changes ──────────────────────────────────────────────────────────
  void moveUp() {
    if (currentLane > 0 && !isChangingLane && !isCrashed) {
      currentLane--;
      targetY = laneYs[currentLane];
      isChangingLane = true;
    }
  }

  void moveDown() {
    if (currentLane < 2 && !isChangingLane && !isCrashed) {
      currentLane++;
      targetY = laneYs[currentLane];
      isChangingLane = true;
    }
  }

  // ── Update ────────────────────────────────────────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);

    // Lane change lerp
    if (isChangingLane) {
      final diff = targetY - position.y;
      if (diff.abs() < 3) {
        position.y = targetY;
        isChangingLane = false;
      } else {
        position.y += diff.sign * laneChangeSpeed * dt;
      }
    }

    // Turbo
    if (isTurbo) {
      turboTimer -= dt;
      if (turboTimer <= 0) {
        isTurbo = false;
        turboTimer = 0;
      }
    }

    // Crash wobble
    if (isCrashed) {
      crashTimer -= dt;
      _wobble = sin(crashTimer * 30) * 6;
      if (crashTimer <= 0) {
        isCrashed = false;
        _wobble = 0;
      }
    }

    // Exhaust
    _exhaustTimer += dt;
    if (_exhaustTimer > 0.04) {
      _exhaustTimer = 0;
      final speedMult = isTurbo ? 2.5 : 1.0;
      _exhausts.add(_ExhaustParticle(
        x: position.x - GameConfig.carWidth / 2 - 4,
        y: position.y + _rng.nextDouble() * 10 - 5,
        vx: -120 * speedMult - _rng.nextDouble() * 40,
        life: isTurbo ? 0.35 : 0.22,
        size: isTurbo ? 10 : 6,
        isTurbo: isTurbo,
      ));
    }
    for (final e in _exhausts) {
      e.update(dt);
    }
    _exhausts.removeWhere((e) => e.life <= 0);
  }

  void activateTurbo() {
    isTurbo = true;
    turboTimer = GameConfig.turboDuration;
  }

  void activateShield() {
    isShielded = true;
  }

  void triggerCrash() {
    if (isShielded) {
      isShielded = false;
      return;
    }
    isCrashed = true;
    crashTimer = 0.5;
    _wobble = 8;
  }

  // ── Render ────────────────────────────────────────────────────────────────
  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(0, _wobble);

    // Exhaust particles (behind car)
    for (final e in _exhausts) {
      e.render(canvas);
    }

    // Turbo flame trail
    if (isTurbo) {
      _drawTurboFlame(canvas);
    }

    // Shield bubble
    if (isShielded) {
      _drawShield(canvas);
    }

    // Car body
    _drawCar(canvas);

    canvas.restore();
  }

  void _drawCar(Canvas canvas) {
    const w = GameConfig.carWidth;
    const h = GameConfig.carHeight;

    // Enhanced ground shadow for depth (blur removed for performance)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(5, h * 0.55), width: w * 1.1, height: h * 0.25),
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );

    // Car Body Gradient (Metallic sleek finish)
    final bodyRect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final lightColor = HSLColor.fromColor(skin.bodyColor)
        .withLightness((HSLColor.fromColor(skin.bodyColor).lightness + 0.15).clamp(0.0, 1.0))
        .toColor();
    final darkColor = HSLColor.fromColor(skin.bodyColor)
        .withLightness((HSLColor.fromColor(skin.bodyColor).lightness - 0.2).clamp(0.0, 1.0))
        .toColor();
    
    // Ultra-Aggressive Hypercar Profile
    final bodyPath = Path()
      ..moveTo(-w * 0.48, h * 0.3) // Rear corner
      ..lineTo(-w * 0.52, h * 0.15) // Rear center bumper
      ..lineTo(-w * 0.52, -h * 0.15)
      ..lineTo(-w * 0.48, -h * 0.3)
      ..quadraticBezierTo(-w * 0.25, -h * 0.45, 0, -h * 0.4) // Side skirts/vents
      ..quadraticBezierTo(w * 0.2, -h * 0.38, w * 0.4, -h * 0.28) // Front fenders
      ..lineTo(w * 0.5, -h * 0.15) // Front nose edge
      ..lineTo(w * 0.55, 0) // Front sharp splitter tip
      ..lineTo(w * 0.5, h * 0.15)
      ..lineTo(w * 0.4, h * 0.28)
      ..quadraticBezierTo(w * 0.2, h * 0.38, 0, h * 0.4)
      ..quadraticBezierTo(-w * 0.25, h * 0.45, -w * 0.48, h * 0.3)
      ..close();

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [lightColor, skin.bodyColor, darkColor],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(bodyRect);

    canvas.drawPath(bodyPath, bodyPaint);

    // Glossy Hypercar Highlight
    final glossPath = Path()
      ..moveTo(-w * 0.3, -h * 0.2)
      ..lineTo(0, -h * 0.3)
      ..lineTo(w * 0.3, -h * 0.15)
      ..quadraticBezierTo(0, -h * 0.15, -w * 0.3, -h * 0.1)
      ..close();
      
    canvas.drawPath(
      glossPath,
      Paint()..color = Colors.white.withValues(alpha: 0.15),
    );

    // Modern Aggressive Racing Stripes
    final stripePath = Path()
      ..moveTo(-w * 0.48, -h * 0.12)
      ..lineTo(w * 0.48, -h * 0.08)
      ..lineTo(w * 0.48, h * 0.08)
      ..lineTo(-w * 0.48, h * 0.12)
      ..close();

    canvas.drawPath(
      stripePath,
      Paint()
        ..color = skin.accentColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      stripePath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Hypercar Jet-Fighter Canopy (Tinted glass)
    final roofPath = Path()
      ..moveTo(-w * 0.15, 0)
      ..lineTo(-w * 0.1, -h * 0.25) // Rear window pillar
      ..quadraticBezierTo(w * 0.1, -h * 0.3, w * 0.2, -h * 0.25) // Side window curve
      ..lineTo(w * 0.3, -h * 0.12) // Front windshield pillar
      ..quadraticBezierTo(w * 0.35, 0, w * 0.3, h * 0.12)
      ..lineTo(w * 0.2, h * 0.25)
      ..quadraticBezierTo(w * 0.1, h * 0.3, -w * 0.1, h * 0.25)
      ..lineTo(-w * 0.15, 0);

    final roofPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          skin.windowColor.withValues(alpha: 0.95),
          skin.windowColor.withValues(alpha: 0.5),
          const Color(0xFF111111).withValues(alpha: 0.9),
        ],
      ).createShader(bodyRect);
    
    canvas.drawPath(roofPath, roofPaint);
    
    // Window highlight / glare
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    
    // Windshield bright glare streak
    canvas.drawLine(
      Offset(w * 0.1, -h * 0.25),
      Offset(w * 0.28, -h * 0.1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Aggressive LED Headlights (Optimized)
    final headlightBloom = Paint()
      ..color = isTurbo ? const Color(0xFF00E5FF).withValues(alpha: 0.5) : const Color(0xFFE0F7FA).withValues(alpha: 0.5);
    final headlightCore = Paint()
      ..color = Colors.white;
    
    // Angry Shark-Eye Headlights
    final topHeadlight = Path()
      ..moveTo(w * 0.38, -h * 0.35)
      ..lineTo(w * 0.48, -h * 0.22)
      ..lineTo(w * 0.4, -h * 0.18)
      ..lineTo(w * 0.35, -h * 0.28)
      ..close();

    final botHeadlight = Path()
      ..moveTo(w * 0.38, h * 0.35)
      ..lineTo(w * 0.48, h * 0.22)
      ..lineTo(w * 0.4, h * 0.18)
      ..lineTo(w * 0.35, h * 0.28)
      ..close();

    canvas.drawPath(topHeadlight, headlightBloom);
    canvas.drawPath(topHeadlight, headlightCore);
    canvas.drawPath(botHeadlight, headlightBloom);
    canvas.drawPath(botHeadlight, headlightCore);
    
    // Modern Taillights (Neon Bar styling Optimized)
    final taillightGlow = Paint()
      ..color = const Color(0xFFFF1744).withValues(alpha: 0.5);
    final taillightCore = Paint()
      ..color = const Color(0xFFFF8A80);

    final topTailRect = RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.5, -h * 0.38, w * 0.05, h * 0.18), const Radius.circular(2));
    final botTailRect = RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.5, h * 0.2, w * 0.05, h * 0.18), const Radius.circular(2));

    canvas.drawRRect(topTailRect, taillightGlow);
    canvas.drawRRect(topTailRect, taillightCore);
    canvas.drawRRect(botTailRect, taillightGlow);
    canvas.drawRRect(botTailRect, taillightCore);

    // Massive Carbon-Fiber Hypercar Racing Wing
    final spoilerPath = Path()
      ..moveTo(-w * 0.38, -h * 0.42)
      ..lineTo(-w * 0.35, -h * 0.35)
      ..lineTo(-w * 0.35, h * 0.35)
      ..lineTo(-w * 0.38, h * 0.42)
      ..lineTo(-w * 0.48, h * 0.42)
      ..lineTo(-w * 0.48, -h * 0.42)
      ..close();

    canvas.drawPath(
      spoilerPath,
      Paint()..color = const Color(0xFF151515),
    );

    // Spoiler Side Plates
    canvas.drawRect(Rect.fromLTWH(-w * 0.5, -h * 0.44, w * 0.12, h * 0.04), Paint()..color = skin.accentColor);
    canvas.drawRect(Rect.fromLTWH(-w * 0.5, h * 0.4, w * 0.12, h * 0.04), Paint()..color = skin.accentColor);

    // ── Wheels ────────────────────────────────────────────────────────────────
    _drawWheel(canvas, const Offset(w * 0.28, -h * 0.48));
    _drawWheel(canvas, const Offset(w * 0.28, h * 0.48));
    _drawWheel(canvas, const Offset(-w * 0.28, -h * 0.48));
    _drawWheel(canvas, const Offset(-w * 0.28, h * 0.48));
  }

  void _drawWheel(Canvas canvas, Offset c) {
    // Large prominent racing tires
    canvas.drawCircle(c, 13.5, Paint()..color = const Color(0xFF0A0A0A));
    // Tire tread edge / depth
    canvas.drawCircle(
      c, 12.5, 
      Paint()
        ..color = const Color(0xFF2C2C2C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
    );
    // Dark metallic rim base
    canvas.drawCircle(c, 9, Paint()..color = const Color(0xFF333333));
    
    // Vibrant brake caliper (shows through spokes)
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 7),
      -0.8, 1.6, false,
      Paint()
        ..color = skin.accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    
    // Sophisticated alloy rim spokes
    final spokePaint = Paint()
      ..color = const Color(0xFFF5F5F5)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 5; i++) { // Premium 5-spoke star design
      final angle = i * 2 * 3.14159 / 5;
      canvas.drawLine(
        c,
        Offset(c.dx + 8.5 * cos(angle), c.dy + 8.5 * sin(angle)),
        spokePaint,
      );
    }
    
    // Hub center cap
    canvas.drawCircle(c, 3.5, Paint()..color = const Color(0xFF111111));
    canvas.drawCircle(c, 1.5, Paint()..color = skin.accentColor);

    // Rim specular highlight
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 10),
      -2.0, 1.2, false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawTurboFlame(Canvas canvas) {
    const w = GameConfig.carWidth;
    final flameLength = 50.0 + sin(_exhaustTimer * 60) * 15;
    
    // High-tech blue/cyan plasma flame
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, const Color(0xFF00E5FF), const Color(0xFF2979FF), Colors.transparent],
        stops: const [0.1, 0.4, 0.7, 1.0],
      ).createShader(Rect.fromCenter(center: Offset(-w * 0.5 - flameLength / 2, 0), width: flameLength, height: 26));

    // Flame outer glow (Optimized)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-w * 0.5 - flameLength / 2, 0), width: flameLength, height: 24),
      paint,
    );
    
    // Flame bright core
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-w * 0.5 - flameLength * 0.4, 0), width: flameLength * 0.7, height: 10),
      Paint()..color = Colors.white,
    );
  }

  void _drawShield(Canvas canvas) {
    const w = GameConfig.carWidth;
    const h = GameConfig.carHeight;
    
    // Pulsing energy forcefield
    final time = DateTime.now().millisecondsSinceEpoch;
    final pulse = 1.0 + sin(time / 200) * 0.05;
    final activeOval = Rect.fromCenter(center: Offset.zero, width: w * 1.3 * pulse, height: h * 1.5 * pulse);

    final gradientPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x0000E5FF),
          const Color(0x2200E5FF),
          const Color(0x6600E5FF),
          const Color(0xCC00BFFF),
        ],
        stops: const [0.0, 0.6, 0.85, 1.0],
      ).createShader(activeOval);

    // Shield fill
    canvas.drawOval(activeOval, gradientPaint);
    
    // Tech grid/border effect (Optimized)
    final borderPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawOval(activeOval, borderPaint);
    
    // Orbiting energy sweeps for sci-fi look (Optimized)
    final sweepAngle = (time / 400) % (2 * pi);
    canvas.drawArc(
      activeOval,
      sweepAngle,
      pi / 2,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    
    canvas.drawArc(
      activeOval,
      sweepAngle + pi,
      pi / 2,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  // Collision hitbox (adjusted for sleek body)
  Rect get hitbox => Rect.fromCenter(
        center: Offset(position.x, position.y),
        width: GameConfig.carWidth * 0.85,
        height: GameConfig.carHeight * 0.75,
      );
}

// ── Exhaust Particle ─────────────────────────────────────────────────────────

class _ExhaustParticle {
  double x, y, vx;
  double life;
  double maxLife;
  double size;
  bool isTurbo;

  _ExhaustParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.life,
    required this.size,
    required this.isTurbo,
  }) : maxLife = life;

  void update(double dt) {
    x += vx * dt;
    life -= dt;
    size *= (1 - dt * 2.5); // Smoother dissipation
  }

  void render(Canvas canvas) {
    final alpha = (life / maxLife).clamp(0.0, 1.0);
    // Neon plasma exhaust for turbo, realistic smoke for normal
    final color = isTurbo
        ? Color.lerp(const Color(0xFF00E5FF), const Color(0xFF2979FF), 1 - alpha)!
            .withValues(alpha: alpha * 0.8)
        : Colors.blueGrey.withValues(alpha: alpha * 0.4);
        
    final paint = Paint()
      ..color = color;
    canvas.drawCircle(Offset(x, y), size.clamp(1, 20), paint);
  }
}
