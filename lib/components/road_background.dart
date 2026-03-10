import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/game_config.dart';

class RoadBackground extends Component {
  double scrollOffset = 0;
  double worldSpeed = GameConfig.initialSpeed;
  double dayNightTimer = 0;
  DayPhase currentPhase = DayPhase.day;

  // Background parallax layers
  final List<_CloudSprite> _clouds = [];
  final List<_TreeSprite> _trees = [];
  final List<_BuildingSprite> _buildings = [];
  final Random _rng = Random();

  double _screenW = 700;
  double _screenH = 600;

  // Road markings
  final List<double> _dashOffsets = [];
  static const double _dashWidth = 50;
  static const double _dashGap = 40;
  static const double _dashSegment = _dashWidth + _dashGap;

  RoadBackground() {
    // Init dash offsets
    for (double x = 0; x < 800; x += _dashSegment) {
      _dashOffsets.add(x);
    }
    // Init clouds
    for (int i = 0; i < 5; i++) {
      _clouds.add(_CloudSprite(x: 100.0 + i * 140, y: 40 + _rng.nextDouble() * 100));
    }
    // Trees
    for (int i = 0; i < 6; i++) {
      _trees.add(_TreeSprite(x: 60.0 + i * 130, y: 230 + _rng.nextDouble() * 40));
    }
    // Buildings
    for (int i = 0; i < 4; i++) {
      _buildings.add(_BuildingSprite(x: 80.0 + i * 180, y: 160));
    }
  }

  @override
  void update(double dt) {
    scrollOffset += worldSpeed * dt;

    // Day/Night cycle
    dayNightTimer += dt;
    final cyclePos = (dayNightTimer % GameConfig.dayNightCycleDuration) /
        GameConfig.dayNightCycleDuration;
    if (cyclePos < 0.25) {
      currentPhase = DayPhase.dawn;
    } else if (cyclePos < 0.5) {
      currentPhase = DayPhase.day;
    } else if (cyclePos < 0.75) {
      currentPhase = DayPhase.dusk;
    } else {
      currentPhase = DayPhase.night;
    }

    // Scroll clouds (slower parallax)
    for (final c in _clouds) {
      c.x -= worldSpeed * 0.25 * dt;
      if (c.x < -100) {
        c.x = _screenW + 80;
      }
    }
    for (final t in _trees) {
      t.x -= worldSpeed * 0.6 * dt;
      if (t.x < -60) {
        t.x = _screenW + 60;
      }
    }
    for (final b in _buildings) {
      b.x -= worldSpeed * 0.4 * dt;
      if (b.x < -100) {
        b.x = _screenW + 100;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    _drawSky(canvas);
    _drawBuildings(canvas);
    _drawTrees(canvas);
    _drawClouds(canvas);
    _drawRoad(canvas);
    _drawRoadMarkings(canvas);
    _drawLaneLines(canvas);
  }

  // ── Sky ────────────────────────────────────────────────────────────────────
  void _drawSky(Canvas canvas) {
    Color top, bottom;
    switch (currentPhase) {
      case DayPhase.dawn:
        top = const Color(0xFF3949AB);
        bottom = const Color(0xFFFFB74D);
        break;
      case DayPhase.day:
        top = const Color(0xFF29B6F6);
        bottom = const Color(0xFFB3E5FC);
        break;
      case DayPhase.dusk:
        top = const Color(0xFF7B1FA2);
        bottom = const Color(0xFFFF8A65);
        break;
      case DayPhase.night:
        top = const Color(0xFF1A237E);
        bottom = const Color(0xFF3949AB);
        break;
    }
    final grad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [top, bottom],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, _screenW, 280),
      Paint()
        ..shader = grad.createShader(Rect.fromLTWH(0, 0, _screenW, 280)),
    );

    // Stars (night)
    if (currentPhase == DayPhase.night || currentPhase == DayPhase.dawn) {
      final starPaint = Paint()
        ..color = Colors.white.withValues(alpha: 
            currentPhase == DayPhase.night ? 0.7 : 0.3);
      final starPositions = [
        const Offset(80, 40), const Offset(200, 25), const Offset(320, 60),
        const Offset(450, 30), const Offset(560, 55), const Offset(650, 20),
        const Offset(140, 80), const Offset(390, 90), const Offset(500, 70),
      ];
      for (final s in starPositions) {
        canvas.drawCircle(s, 2, starPaint);
      }
    }

    if (currentPhase == DayPhase.day || currentPhase == DayPhase.dawn) {
      final sunPaint = Paint()
        ..color = const Color(0xFFFFE082).withValues(alpha: 0.5);
      canvas.drawCircle(const Offset(600, 80), 36, sunPaint);
      canvas.drawCircle(
          const Offset(600, 80), 28,
          Paint()..color = const Color(0xFFFFD54F));
    } else if (currentPhase == DayPhase.night) {
      canvas.drawCircle(
          const Offset(600, 80), 24,
          Paint()..color = const Color(0xFFFFF59D));
      // Moon crater
      canvas.drawCircle(
          const Offset(592, 74), 6,
          Paint()..color = const Color(0xFFFFF176));
    }
  }

  // ── Scenery ────────────────────────────────────────────────────────────────
  void _drawBuildings(Canvas canvas) {
    for (final b in _buildings) {
      b.render(canvas, currentPhase);
    }
  }

  void _drawTrees(Canvas canvas) {
    for (final t in _trees) {
      t.render(canvas, currentPhase);
    }
  }

  void _drawClouds(Canvas canvas) {
    if (currentPhase == DayPhase.night) {
      return;
    }
    for (final c in _clouds) {
      c.render(canvas, currentPhase);
    }
  }

  // ── Road ───────────────────────────────────────────────────────────────────
  void _drawRoad(Canvas canvas) {
    // Grass/ground - Bright vibrant green
    final groundColor = currentPhase == DayPhase.night
        ? const Color(0xFF2E7D32) // Darker green for night
        : const Color(0xFF64DD17); // Bright lime green for day
    canvas.drawRect(
      Rect.fromLTWH(0, 270, _screenW, _screenH - 270),
      Paint()..color = groundColor,
    );

    // Road surface - smooth asphalt
    final roadColor = currentPhase == DayPhase.night
        ? const Color(0xFF37474F)
        : const Color(0xFF546E7A);
    canvas.drawRect(
      Rect.fromLTWH(0, 290, _screenW, 280),
      Paint()..color = roadColor,
    );

    // Road edges (white)
    final edgePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 5;
    canvas.drawLine(const Offset(0, 295), Offset(_screenW, 295), edgePaint);
    canvas.drawLine(const Offset(0, 563), Offset(_screenW, 563), edgePaint);

    // Roadside curb - Playful red/white racing styling
    final curbPaintRed = Paint()..color = const Color(0xFFFF1744);
    final curbPaintWhite = Paint()..color = Colors.white;

    final offset = scrollOffset % 60;
    for (double x = -60 + offset; x < _screenW + 60; x += 60) {
      canvas.drawRect(Rect.fromLTWH(x - offset, 285, 30, 8), curbPaintRed);
      canvas.drawRect(Rect.fromLTWH(x - offset + 30, 285, 30, 8), curbPaintWhite);
      
      canvas.drawRect(Rect.fromLTWH(x - offset, 556, 30, 8), curbPaintRed);
      canvas.drawRect(Rect.fromLTWH(x - offset + 30, 556, 30, 8), curbPaintWhite);
    }
  }

  void _drawRoadMarkings(Canvas canvas) {
    final dashPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.5)
      ..strokeWidth = 4;

    final offset = scrollOffset % _dashSegment;
    for (double x = -_dashSegment + offset; x < _screenW + _dashSegment; x += _dashSegment) {
      canvas.drawLine(
        Offset(x - offset, 383),
        Offset(x - offset + _dashWidth, 383),
        dashPaint,
      );
      canvas.drawLine(
        Offset(x - offset, 476),
        Offset(x - offset + _dashWidth, 476),
        dashPaint,
      );
    }
  }

  void _drawLaneLines(Canvas canvas) {
    // subtle lane shading
    final shader = LinearGradient(
      colors: [
        Colors.transparent,
        Colors.black.withValues(alpha: 0.12),
        Colors.transparent,
      ],
      stops: const [0, 0.5, 1],
    ).createShader(Rect.fromLTWH(0, 295, _screenW, 90));
    canvas.drawRect(
      Rect.fromLTWH(0, 295, _screenW, 90),
      Paint()..shader = shader,
    );
  }

  void setScreenSize(double w, double h) {
    _screenW = w;
    _screenH = h;
  }
}

// ─── Scenery Sprites ─────────────────────────────────────────────────────────

class _CloudSprite {
  double x, y;
  _CloudSprite({required this.x, required this.y});

  void render(Canvas canvas, DayPhase phase) {
    final opacity = phase == DayPhase.day ? 0.95 : 0.6;
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    canvas.drawCircle(Offset(x, y), 26, paint);
    canvas.drawCircle(Offset(x + 24, y + 8), 20, paint);
    canvas.drawCircle(Offset(x - 22, y + 10), 18, paint);
    canvas.drawCircle(Offset(x + 12, y - 12), 22, paint);
  }
}

class _TreeSprite {
  double x, y;
  _TreeSprite({required this.x, required this.y});

  void render(Canvas canvas, DayPhase phase) {
    // Chunky cartoon tree trunk
    final trunkPaint = Paint()..color = const Color(0xFF795548);
    canvas.drawRect(Rect.fromLTWH(x - 6, y, 12, 30), trunkPaint);
    
    // Vibrant cartoon leaves
    final leafColor = phase == DayPhase.night
        ? const Color(0xFF2E7D32)
        : const Color(0xFF00E676);
    final leafPaint = Paint()..color = leafColor;
    
    canvas.drawCircle(Offset(x, y - 4), 26, leafPaint);
    canvas.drawCircle(Offset(x - 14, y + 10), 18, leafPaint);
    canvas.drawCircle(Offset(x + 14, y + 10), 18, leafPaint);
    
    // Glossy leaf highlights
    if (phase == DayPhase.day || phase == DayPhase.dawn) {
      canvas.drawCircle(Offset(x - 6, y - 12), 8, Paint()..color = Colors.white.withValues(alpha: 0.3));
    }
  }
}

class _BuildingSprite {
  double x, y;
  _BuildingSprite({required this.x, required this.y});

  void render(Canvas canvas, DayPhase phase) {
    final bColor = phase == DayPhase.night
        ? const Color(0xFF283593) // Deeper blue for night
        : const Color(0xFF42A5F5); // Playful light blue for day
    final winColor = phase == DayPhase.night
        ? const Color(0xFFFFEA00).withValues(alpha: 0.95) // Bright glowing yellow
        : const Color(0xFFE3F2FD).withValues(alpha: 0.8); // Light cyan reflection

    // Main block with border
    canvas.drawRect(Rect.fromLTWH(x, y, 60, 95), Paint()..color = bColor);
    canvas.drawRect(Rect.fromLTWH(x, y, 60, 95), Paint()..color = Colors.black.withValues(alpha: 0.2)..style = PaintingStyle.stroke..strokeWidth = 2);
    
    // Wing
    canvas.drawRect(Rect.fromLTWH(x + 65, y + 25, 40, 70), Paint()..color = bColor.withValues(alpha: 0.85));

    // Windows (Chunky)
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 8 + col * 18, y + 10 + row * 20, 10, 12),
            const Radius.circular(2)
          ),
          Paint()..color = winColor,
        );
      }
    }
  }
}
