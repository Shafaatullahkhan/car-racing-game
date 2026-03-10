import 'package:flutter/material.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum GameState { idle, playing, paused, gameOver }

enum PowerUpType { turbo, shield, magnet }

enum DayPhase { dawn, day, dusk, night }

// ─── Car Skin Definitions ─────────────────────────────────────────────────────

class CarSkin {
  final String id;
  final String name;
  final Color bodyColor;
  final Color accentColor;
  final Color windowColor;
  final int unlockCoins; // 0 = free
  final String emoji;

  const CarSkin({
    required this.id,
    required this.name,
    required this.bodyColor,
    required this.accentColor,
    required this.windowColor,
    required this.unlockCoins,
    required this.emoji,
  });
}

class GameConfig {
  // Screen / World
  static const double worldHeight = 600.0;
  static const double laneY1 = 340.0; // top lane center
  static const double laneY2 = 430.0; // middle lane center
  static const double laneY3 = 520.0; // bottom lane center

  // Car
  static const double carWidth = 90.0;
  static const double carHeight = 50.0;
  static const double carX = 140.0;

  // Speed
  static const double initialSpeed = 280.0;
  static const double maxSpeed = 700.0;
  static const double speedIncrement = 12.0; // per second
  static const double turboMultiplier = 2.0;
  static const double turboDuration = 3.0; // seconds

  // Obstacles
  static const double minObstacleGap = 350.0;
  static const double obstacleWidth = 90.0;
  static const double obstacleHeight = 50.0;

  // Coins
  static const double coinSize = 22.0;
  static const int scorePerCoin = 5;
  static const int scorePerMeter = 1;

  // Day/Night cycle
  static const double dayNightCycleDuration = 60.0; // seconds for full cycle

  // Car skins
  static const List<CarSkin> carSkins = [
    CarSkin(
      id: 'classic_red',
      name: 'Classic Red',
      bodyColor: Color(0xFFE53935),
      accentColor: Color(0xFFB71C1C),
      windowColor: Color(0xFF90CAF9),
      unlockCoins: 0,
      emoji: '🔴',
    ),
    CarSkin(
      id: 'ocean_blue',
      name: 'Ocean Blue',
      bodyColor: Color(0xFF1E88E5),
      accentColor: Color(0xFF0D47A1),
      windowColor: Color(0xFFB3E5FC),
      unlockCoins: 100,
      emoji: '🔵',
    ),
    CarSkin(
      id: 'toxic_green',
      name: 'Toxic Green',
      bodyColor: Color(0xFF43A047),
      accentColor: Color(0xFF1B5E20),
      windowColor: Color(0xFFC8E6C9),
      unlockCoins: 200,
      emoji: '🟢',
    ),
    CarSkin(
      id: 'solar_yellow',
      name: 'Solar Yellow',
      bodyColor: Color(0xFFFDD835),
      accentColor: Color(0xFFF57F17),
      windowColor: Color(0xFFFFF9C4),
      unlockCoins: 350,
      emoji: '🟡',
    ),
    CarSkin(
      id: 'phantom_black',
      name: 'Phantom Black',
      bodyColor: Color(0xFF212121),
      accentColor: Color(0xFF00E5FF),
      windowColor: Color(0xFF00E5FF),
      unlockCoins: 500,
      emoji: '⚫',
    ),
    CarSkin(
      id: 'gold_rush',
      name: 'Gold Rush',
      bodyColor: Color(0xFFFFD700),
      accentColor: Color(0xFFFF8F00),
      windowColor: Color(0xFFFFF8E1),
      unlockCoins: 1000,
      emoji: '🏆',
    ),
  ];
}
