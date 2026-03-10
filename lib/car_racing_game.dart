import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'components/player_car.dart';
import 'components/obstacle_car.dart';
import 'components/collectibles.dart';
import 'components/road_background.dart';
import 'utils/game_config.dart';
import 'utils/sound_manager.dart';

class CarRacingGame extends FlameGame with HasKeyboardHandlerComponents, TapCallbacks {
  // Callbacks → Flutter UI
  final VoidCallback onGameOver;
  final Function(int score, int coins, int meters) onUpdate;
  final Function(bool isNewRecord) onNewRecord;
  final CarSkin selectedSkin;

  // ── State ──────────────────────────────────────────────────────────────────
  GameState _state = GameState.idle;
  GameState get state => _state;

  // ── Score ──────────────────────────────────────────────────────────────────
  static const int initialScore = 0;
  int _score = 0;
  int _sessionCoins = 0;
  double _distanceMeters = 0;

  // ── World ──────────────────────────────────────────────────────────────────
  double _worldSpeed = GameConfig.initialSpeed;
  double _gameTime = 0;

  // ── Components ─────────────────────────────────────────────────────────────
  PlayerCar? _player;
  RoadBackground? _road;
  final List<ObstacleCar> _obstacles = [];
  final List<CoinItem> _coins = [];
  final List<PowerUpItem> _powerUps = [];

  // ── Spawn timers ───────────────────────────────────────────────────────────
  double _obstacleTimer = 0;
  double _nextObstacleIn = 2.0;
  double _coinTimer = 0;
  double _nextCoinIn = 1.5;
  double _powerUpTimer = 0;
  double _nextPowerUpIn = 12.0;

  // ── Effects ────────────────────────────────────────────────────────────────
  bool _magnetActive = false;
  double _magnetTimer = 0;

  // ── Crash feedback ─────────────────────────────────────────────────────────
  double _screenShake = 0;
  bool _flashRed = false;
  double _flashTimer = 0;

  final Random _rng = Random();

  CarRacingGame({
    required this.onGameOver,
    required this.onUpdate,
    required this.onNewRecord,
    required this.selectedSkin,
  });

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _road = RoadBackground();
    await add(_road!);
    _player = PlayerCar(skin: selectedSkin);
    await add(_player!);
    _state = GameState.playing;
    SoundManager.instance.startEngine();
    SoundManager.instance.startBgm();
  }

  @override
  void onGameResize(Vector2 s) {
    super.onGameResize(s);
    _road?.setScreenSize(s.x, s.y);
  }

  // ── Update loop ────────────────────────────────────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);
    if (_state != GameState.playing) return;

    _gameTime += dt;
    _distanceMeters += _worldSpeed * dt / 80;
    _score += (_worldSpeed * dt / 80).round();

    // Gradually increase speed
    _worldSpeed = (_worldSpeed + GameConfig.speedIncrement * dt)
        .clamp(0, GameConfig.maxSpeed);
    if (_player?.isTurbo ?? false) {
      _road?.worldSpeed = _worldSpeed * GameConfig.turboMultiplier;
    } else {
      _road?.worldSpeed = _worldSpeed;
    }

    // Magnet timer
    if (_magnetActive) {
      _magnetTimer -= dt;
      if (_magnetTimer <= 0) _magnetActive = false;
    }

    // Screen shake
    if (_screenShake > 0) _screenShake -= dt * 12;
    if (_flashRed) {
      _flashTimer -= dt;
      if (_flashTimer <= 0) _flashRed = false;
    }

    _spawnObstacles(dt);
    _spawnCoins(dt);
    _spawnPowerUps(dt);
    _updateObstacles(dt);
    _updateCoins(dt);
    _updatePowerUps(dt);
    _checkCollisions();

    onUpdate(_score, _sessionCoins, _distanceMeters.round());
  }

  // ── Spawning ───────────────────────────────────────────────────────────────
  void _spawnObstacles(double dt) {
    _obstacleTimer += dt;
    if (_obstacleTimer >= _nextObstacleIn) {
      _obstacleTimer = 0;
      _nextObstacleIn = (1.5 - _gameTime * 0.005).clamp(0.7, 2.0)
          + _rng.nextDouble() * 0.6;
      // spawn 1-2 obstacles, different lanes
      final lanes = [0, 1, 2]..shuffle(_rng);
      final count = _rng.nextDouble() < 0.35 ? 2 : 1;
      for (int i = 0; i < count; i++) {
        final obs = ObstacleCar(
          laneY: GameConfig.laneY1 + lanes[i] * 90,
          worldSpeed: _worldSpeed,
        );
        _obstacles.add(obs);
        add(obs);
      }
    }
  }

  void _spawnCoins(double dt) {
    _coinTimer += dt;
    if (_coinTimer >= _nextCoinIn) {
      _coinTimer = 0;
      _nextCoinIn = 0.8 + _rng.nextDouble() * 1.0;
      final lane = _rng.nextInt(3);
      final laneY = GameConfig.laneY1 + lane * 90.0;
      // Spawn row of 3-5 coins
      final count = 3 + _rng.nextInt(3);
      for (int i = 0; i < count; i++) {
        final coin = CoinItem(
          laneY: laneY,
          worldSpeed: _worldSpeed,
        );
        coin.position.x = 700 + i * 45.0;
        _coins.add(coin);
        add(coin);
      }
    }
  }

  void _spawnPowerUps(double dt) {
    _powerUpTimer += dt;
    if (_powerUpTimer >= _nextPowerUpIn) {
      _powerUpTimer = 0;
      _nextPowerUpIn = 10 + _rng.nextDouble() * 8;
      final lane = _rng.nextInt(3);
      const types = PowerUpType.values;
      final type = types[_rng.nextInt(types.length)];
      final pu = PowerUpItem(
        laneY: GameConfig.laneY1 + lane * 90.0,
        type: type,
        worldSpeed: _worldSpeed,
      );
      _powerUps.add(pu);
      add(pu);
    }
  }

  // ── Update items ───────────────────────────────────────────────────────────
  void _updateObstacles(double dt) {
    for (final o in _obstacles) {
      o.worldSpeed = _worldSpeed;
    }
    _obstacles.removeWhere((o) {
      if (o.isOffScreen) { remove(o); return true; }
      return false;
    });
  }

  void _updateCoins(double dt) {
    // Magnet effect
    if (_magnetActive) {
      for (final c in _coins) {
        if (!c.collected && _player != null) {
          final dx = _player!.position.x - c.position.x;
          final dy = _player!.position.y - c.position.y;
          final dist = sqrt(dx * dx + dy * dy);
          if (dist < 180) {
            c.position.x += dx * 4 * dt;
            c.position.y += dy * 4 * dt;
          }
        }
      }
    }
    for (final c in _coins) {
      c.worldSpeed = _worldSpeed;
    }
    _coins.removeWhere((c) {
      if (c.isOffScreen) { remove(c); return true; }
      return false;
    });
  }

  void _updatePowerUps(double dt) {
    for (final p in _powerUps) {
      p.worldSpeed = _worldSpeed;
    }
    _powerUps.removeWhere((p) {
      if (p.isOffScreen) { remove(p); return true; }
      return false;
    });
  }

  // ── Collisions ─────────────────────────────────────────────────────────────
  void _checkCollisions() {
    if (_player == null) return;
    final playerHB = _player!.hitbox;

    // Obstacles
    for (final obs in _obstacles) {
      if (!obs.isOffScreen && playerHB.overlaps(obs.hitbox)) {
        _handleCrash();
        return;
      }
    }

    // Coins
    for (final coin in _coins) {
      if (!coin.collected && playerHB.overlaps(coin.hitbox)) {
        coin.collect();
        _sessionCoins++;
        _score += GameConfig.scorePerCoin;
        SoundManager.instance.playCoin();
      }
    }

    // Power-ups
    for (final pu in _powerUps) {
      if (!pu.collected && playerHB.overlaps(pu.hitbox)) {
        pu.collected = true;
        pu.isOffScreen = true;
        _activatePowerUp(pu.type);
      }
    }
  }

  void _handleCrash() {
    if (_player == null) return;
    if (_player!.isShielded) {
      _player!.triggerCrash(); // consumes shield
      _screenShake = 0.3;
      _flashRed = true;
      _flashTimer = 0.2;
      SoundManager.instance.playCrash();
      return;
    }
    _state = GameState.gameOver;
    _player!.triggerCrash();
    _screenShake = 0.6;
    _flashRed = true;
    _flashTimer = 0.5;
    SoundManager.instance.playCrash();
    SoundManager.instance.stopEngine();
    SoundManager.instance.stopBgm();
    _finishGame();
  }

  Future<void> _finishGame() async {
    await Future.delayed(const Duration(milliseconds: 600));
    onGameOver();
  }

  void _activatePowerUp(PowerUpType type) {
    if (_player == null) return;
    switch (type) {
      case PowerUpType.turbo:
        _player!.activateTurbo();
        SoundManager.instance.playTurbo();
        break;
      case PowerUpType.shield:
        _player!.activateShield();
        SoundManager.instance.playShield();
        break;
      case PowerUpType.magnet:
        _magnetActive = true;
        _magnetTimer = 6.0;
        break;
    }
  }

  // ── Input ──────────────────────────────────────────────────────────────────
  void moveUp() => _player?.moveUp();
  void moveDown() => _player?.moveDown();

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    super.onKeyEvent(event, keysPressed);
    if (_state != GameState.playing) return KeyEventResult.ignored;
    
    if (event is KeyDownEvent) {
      if (keysPressed.contains(LogicalKeyboardKey.arrowUp)) moveUp();
      if (keysPressed.contains(LogicalKeyboardKey.arrowDown)) moveDown();
      if (keysPressed.contains(LogicalKeyboardKey.space)) togglePause();
    }
    return KeyEventResult.handled;
  }

  void startGame() {
    _state = GameState.playing;
    _score = 0;
    _sessionCoins = 0;
    _distanceMeters = 0;
    _gameTime = 0;
    _worldSpeed = GameConfig.initialSpeed;
    _obstacles.clear();
    _coins.clear();
    _powerUps.clear();
    removeAll(children.whereType<ObstacleCar>());
    removeAll(children.whereType<CoinItem>());
    removeAll(children.whereType<PowerUpItem>());
    SoundManager.instance.startEngine();
    SoundManager.instance.startBgm();
  }

  void resetGame() => startGame();

  void resumeGame() => togglePause();

  @override
  void onTapDown(TapDownEvent event) {
    if (_state == GameState.idle) {
      startGame();
    } else if (_state == GameState.gameOver) {
      resetGame();
    } else if (_state == GameState.paused) {
      resumeGame();
    }
  }

  void togglePause() {
    if (_state == GameState.playing) {
      _state = GameState.paused;
      pauseEngine();
      SoundManager.instance.pauseEngine();
      SoundManager.instance.pauseBgm();
    } else if (_state == GameState.paused) {
      _state = GameState.playing;
      resumeEngine();
      SoundManager.instance.resumeEngine();
      SoundManager.instance.resumeBgm();
    }
  }

  // ── Render ─────────────────────────────────────────────────────────────────
  @override
  void render(Canvas canvas) {
    // Screen shake
    if (_screenShake > 0) {
      canvas.save();
      canvas.translate(
        sin(_gameTime * 80) * _screenShake * 8,
        cos(_gameTime * 60) * _screenShake * 5,
      );
    }

    super.render(canvas);

    // Red flash on crash
    if (_flashRed) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()
          ..color = Colors.red.withValues(alpha: (_flashTimer * 3).clamp(0.0, 0.4)),
      );
    }

    if (_screenShake > 0) canvas.restore();

    // Pause overlay
    if (_state == GameState.paused) _drawPause(canvas);
  }

  void _drawPause(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = Colors.black.withValues(alpha: 0.65),
    );
  }

  // ── Getters ────────────────────────────────────────────────────────────────
  int get score => _score;
  int get sessionCoins => _sessionCoins;
  int get distanceMeters => _distanceMeters.round();
  double get worldSpeed => _worldSpeed;
  bool get magnetActive => _magnetActive;
  double get magnetTimer => _magnetTimer;
  DayPhase get currentPhase => _road?.currentPhase ?? DayPhase.day;
  bool get playerTurbo => _player?.isTurbo ?? false;
  double get turboTimer => _player?.turboTimer ?? 0.0;
  bool get shieldActive => _player?.isShielded ?? false;
}
