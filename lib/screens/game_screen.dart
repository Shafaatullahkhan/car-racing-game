import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../car_racing_game.dart';

import '../utils/game_config.dart';
import '../utils/game_data_manager.dart';
import '../utils/sound_manager.dart';
import '../game_over_overlay.dart';

class GameScreen extends StatefulWidget {
  final CarSkin selectedSkin;
  const GameScreen({super.key, required this.selectedSkin});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late CarRacingGame _game;
  int _score = 0;
  int _coins = 0;
  int _meters = 0;
  bool _gameOver = false;
  bool _isNewRecord = false;
  bool _isPaused = false;
  Offset? _swipeStart;

  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(fn);
    });
  }

  @override
  void initState() {
    super.initState();
    _game = CarRacingGame(
      selectedSkin: widget.selectedSkin,
      onGameOver: _handleGameOver,
      onUpdate: (s, c, m) => _safeSetState(() {
        _score = s;
        _coins = c;
        _meters = m;
      }),
      onNewRecord: (v) => _safeSetState(() => _isNewRecord = v),
    );
  }

  Future<void> _handleGameOver() async {
    final isNew = await GameDataManager.instance.saveScore(_score);
    await GameDataManager.instance.addCoins(_coins);
    await GameDataManager.instance.saveBestDistance(_meters);
    if (mounted) setState(() { _gameOver = true; _isNewRecord = isNew; });
    if (isNew) SoundManager.instance.playNewRecord();
  }

  void _restart() {
    setState(() { _gameOver = false; _isNewRecord = false; _score = 0; _coins = 0; _meters = 0; _isPaused = false; });
    _game = CarRacingGame(
      selectedSkin: widget.selectedSkin,
      onGameOver: _handleGameOver,
      onUpdate: (s, c, m) => _safeSetState(() { _score = s; _coins = c; _meters = m; }),
      onNewRecord: (v) => _safeSetState(() => _isNewRecord = v),
    );
  }

  void _togglePause() {
    _game.togglePause();
    setState(() => _isPaused = !_isPaused);
    SoundManager.instance.playClick();
  }

  void _goHome() {
    SoundManager.instance.stopEngine();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      body: Stack(
        children: [
          // ── Flame game ─────────────────────────────────────────────────────
          GestureDetector(
            onPanStart: (d) => _swipeStart = d.localPosition,
            onPanEnd: (d) {
              if (_swipeStart == null || _gameOver) return;
              final dy = d.velocity.pixelsPerSecond.dy;
              if (dy < -200) _game.moveUp();
              if (dy > 200) _game.moveDown();
              _swipeStart = null;
            },
            child: GameWidget(game: _game),
          ),

          // ── HUD ────────────────────────────────────────────────────────────
          SafeArea(child: _buildHUD()),

          // ── Power-up status ────────────────────────────────────────────────
          Positioned(
            bottom: 110,
            right: 16,
            child: _buildPowerUpStatus(),
          ),

          // ── Lane change buttons ────────────────────────────────────────────
          if (!_gameOver)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: _buildLaneButtons(),
            ),

          // ── Pause overlay ──────────────────────────────────────────────────
          if (_isPaused && !_gameOver) _buildPauseOverlay(),

          // ── Game over ──────────────────────────────────────────────────────
          if (_gameOver)
            GameOverOverlay(
              score: _score,
              coins: _coins,
              meters: _meters,
              isNewRecord: _isNewRecord,
              onRestart: _restart,
              onHome: _goHome,
            ),
        ],
      ),
    );
  }

  Widget _buildHUD() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Back
          GestureDetector(
            onTap: _goHome,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.blueAccent, size: 18),
            ),
          ),
          const SizedBox(width: 10),
          // Score
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('SCORE',
                    style: GoogleFonts.fredoka(
                        fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.bold, letterSpacing: 1)),
                Text('$_score',
                    style: GoogleFonts.titanOne(
                        fontSize: 22,
                        color: const Color(0xFFFF6F00),
                        shadows: const [Shadow(color: Colors.black12, blurRadius: 2)])),
              ],
            ),
          ),
          // Coins
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Row(children: [
              const Text('🪙', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text('$_coins',
                  style: GoogleFonts.titanOne(
                      fontSize: 16,
                      color: const Color(0xFFFF9100))),
            ]),
          ),
          const SizedBox(width: 8),
          // Distance
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Row(children: [
              const Icon(Icons.speed_rounded, size: 16, color: Colors.blueAccent),
              const SizedBox(width: 6),
              Text('${_meters}m',
                  style: GoogleFonts.fredoka(
                      fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            ]),
          ),
          const SizedBox(width: 8),
          // Pause
          GestureDetector(
            onTap: _togglePause,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Icon(
                _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                color: Colors.blueAccent,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPowerUpStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_game.playerTurbo)
          _powerBadge('⚡ TURBO', const Color(0xFFFF6F00),
              _game.turboTimer / GameConfig.turboDuration),
        if (_game.shieldActive)
          _powerBadge('🛡 SHIELD', const Color(0xFF00E5FF), 1.0),
        if (_game.magnetActive)
          _powerBadge('🧲 MAGNET', const Color(0xFFE040FB),
              _game.magnetTimer / 6.0),
      ],
    );
  }

  Widget _powerBadge(String label, Color color, double progress) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label,
              style: GoogleFonts.fredoka(
                  fontSize: 11, fontWeight: FontWeight.bold, color: color, letterSpacing: 1)),
          const SizedBox(height: 4),
          SizedBox(
            width: 80,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: color.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildLaneButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _laneBtn(Icons.keyboard_arrow_up_rounded, 'UP', _game.moveUp),
        const SizedBox(width: 20),
        _laneBtn(Icons.keyboard_arrow_down_rounded, 'DOWN', _game.moveDown),
      ],
    );
  }

  Widget _laneBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue.withValues(alpha: 0.3), width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.blueAccent, size: 30),
            Text(label,
                style: GoogleFonts.fredoka(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PAUSED',
                style: GoogleFonts.titanOne(
                    fontSize: 56,
                    color: const Color(0xFFFFD600),
                    shadows: const [Shadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 4)],
                    letterSpacing: 4))
                .animate()
                .fadeIn()
                .scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            _pauseBtn('▶  RESUME', const Color(0xFFFF6F00), _togglePause),
            const SizedBox(height: 12),
            _pauseBtn('🏠  HOME', Colors.white38, _goHome),
          ],
        ),
      ),
    );
  }

  Widget _pauseBtn(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 3),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Text(label,
            style: GoogleFonts.titanOne(
                fontSize: 18, color: color, letterSpacing: 2)),
      ),
    );
  }
}
