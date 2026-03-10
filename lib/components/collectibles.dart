import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/game_config.dart';

// ─── Coin ─────────────────────────────────────────────────────────────────────

class CoinItem extends PositionComponent {
  bool collected = false;
  bool isOffScreen = false;
  double _spinAngle = 0;
  double _collectAnim = 0;
  bool _isCollecting = false;
  double worldSpeed;

  CoinItem({required double laneY, required this.worldSpeed})
      : super(
          size: Vector2(GameConfig.coinSize, GameConfig.coinSize),
          anchor: Anchor.center,
        ) {
    position = Vector2(750, laneY);
  }

  void collect() {
    collected = true;
    _isCollecting = true;
    _collectAnim = 0.4;
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= worldSpeed * dt;
    _spinAngle += dt * 4;
    if (position.x < -50) {
      isOffScreen = true;
    }
    // The following lines were added based on the instruction, assuming 'y' refers to 'position.y'
    // and that these checks are intended for vertical off-screen detection,
    // even though CoinItem primarily moves horizontally.
    // The original instruction snippet had a syntax error 'position.x -= worldSpeed    if (y < -50)'
    // which has been corrected to separate the assignment and the if statements.
    if (position.y < -50) {
      isOffScreen = true;
    }
    if (position.y > GameConfig.worldHeight + 50) {
      isOffScreen = true;
    }
    if (_isCollecting) {
      _collectAnim -= dt;
      position.y -= 60 * dt;
      if (_collectAnim <= 0) {
        isOffScreen = true;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (isOffScreen) {
      return;
    }
    final alpha = _isCollecting ? (_collectAnim / 0.4).clamp(0.0, 1.0) : 1.0;
    final scale = _isCollecting ? (1.0 + (1 - alpha) * 0.5) : 1.0;

    canvas.save();
    canvas.scale(scale, scale);

    // Glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFFC107).withValues(alpha: 0.3 * alpha);
    canvas.drawCircle(Offset.zero, GameConfig.coinSize / 2 + 6, glowPaint);

    // Coin body (squished to simulate spin)
    final squish = (cos(_spinAngle).abs()).clamp(0.2, 1.0);
    final coinPaint = Paint()..color = Color.lerp(
      const Color(0xFFFFB300), // Deeper orange gold
      const Color(0xFFFFE082), // Bright yellow
      (sin(_spinAngle) * 0.5 + 0.5),
    )!.withValues(alpha: alpha);
    
    // Coin Edge (Thickness)
    if (squish < 0.9) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-2, 0),
          width: GameConfig.coinSize * squish,
          height: GameConfig.coinSize,
        ),
        Paint()..color = const Color(0xFFFF8F00).withValues(alpha: alpha), // Darker edge
      );
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: GameConfig.coinSize * squish,
        height: GameConfig.coinSize,
      ),
      coinPaint,
    );

    // $ symbol
    if (squish > 0.5) {
      final textSpan = TextSpan(
        text: '★', // Star instead of cent sign
        style: TextStyle(
          color: const Color(0xFFFF6F00).withValues(alpha: alpha * squish),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      );
      final tp = TextPainter(text: textSpan, textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    }

    canvas.restore();
  }

  Rect get hitbox => Rect.fromCenter(
        center: Offset(position.x, position.y),
        width: GameConfig.coinSize * 1.2,
        height: GameConfig.coinSize * 1.2,
      );
}

// ─── Power-Up ─────────────────────────────────────────────────────────────────

class PowerUpItem extends PositionComponent {
  final PowerUpType type;
  bool collected = false;
  bool isOffScreen = false;
  double _pulseTimer = 0;
  double worldSpeed;

  static const Map<PowerUpType, Color> _colors = {
    PowerUpType.turbo: Color(0xFFFF6F00),
    PowerUpType.shield: Color(0xFF00E5FF),
    PowerUpType.magnet: Color(0xFFE040FB),
  };

  static const Map<PowerUpType, String> _labels = {
    PowerUpType.turbo: '⚡',
    PowerUpType.shield: '🛡',
    PowerUpType.magnet: '🧲',
  };

  PowerUpItem({
    required double laneY,
    required this.type,
    required this.worldSpeed,
  }) : super(
          size: Vector2(44, 44), // Slightly larger
          anchor: Anchor.center,
        ) {
    position = Vector2(750, laneY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= worldSpeed * dt;
    _pulseTimer += dt * 3;
    if (position.x < -60) isOffScreen = true;
  }

  @override
  void render(Canvas canvas) {
    final pulse = (sin(_pulseTimer) * 0.5 + 0.5);
    final color = _colors[type]!;
    final radius = 22.0 + pulse * 4; // Larger pulse radius

    // Glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.2 + pulse * 0.2);
    canvas.drawCircle(Offset.zero, radius + 4 + pulse * 4, glowPaint);

    // Hexagon background (Thicker filled shape for kids)
    final bgPath = _hexPath(radius);
    canvas.drawPath(bgPath, Paint()..color = color);
    
    // Inner bright highlight
    canvas.drawPath(
      _hexPath(radius - 3),
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );
    
    // Outer Border
    canvas.drawPath(
      bgPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Emoji label
    final span = TextSpan(
      text: _labels[type],
      style: const TextStyle(fontSize: 20), // Larger emoji
    );
    final tp = TextPainter(text: span, textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }

  Path _hexPath(double r) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final a = pi / 3 * i - pi / 6;
      final x = r * cos(a);
      final y = r * sin(a);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  Rect get hitbox => Rect.fromCenter(
        center: Offset(position.x, position.y),
        width: 46, // Slightly wider hitbox
        height: 46,
      );
}
