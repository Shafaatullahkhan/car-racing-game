import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/game_config.dart';
import '../utils/game_data_manager.dart';
import '../utils/sound_manager.dart';
import 'game_screen.dart';
import 'garage_screen.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  int _highScore = 0;
  int _totalCoins = 0;
  CarSkin _selectedSkin = GameConfig.carSkins[0];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _loadData();
  }

  Future<void> _loadData() async {
    await SoundManager.instance.init();
    await GameDataManager.instance.init();
    final hs = await GameDataManager.instance.getHighScore();
    final coins = await GameDataManager.instance.getTotalCoins();
    final skinId = await GameDataManager.instance.getSelectedSkin();
    final skin = GameConfig.carSkins.firstWhere(
      (s) => s.id == skinId,
      orElse: () => GameConfig.carSkins[0],
    );
    setState(() {
      _highScore = hs;
      _totalCoins = coins;
      _selectedSkin = skin;
    });
  }

  void _startGame() async {
    await SoundManager.instance.playClick();
    if (!mounted) return;
    Navigator.of(context)
        .push(PageRouteBuilder(
          pageBuilder: (_, a, __) => GameScreen(selectedSkin: _selectedSkin),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ))
        .then((_) => _loadData());
  }

  void _openGarage() async {
    await SoundManager.instance.playClick();
    if (!mounted) return;
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const GarageScreen()))
        .then((_) => _loadData());
  }

  void _openLeaderboard() async {
    await SoundManager.instance.playClick();
    if (!mounted) return;
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LeaderboardScreen()));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD), // Light bright blue
      body: Stack(
        children: [
          _buildAnimatedBg(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  _buildTitle(),
                  const SizedBox(height: 20),
                  _buildStatsBar(),
                  const SizedBox(height: 32),
                  _buildCarPreview(),
                  const SizedBox(height: 32),
                  _buildPlayBtn(),
                  const SizedBox(height: 16),
                  _buildSecondaryBtns(),
                  const SizedBox(height: 16),
                  _buildSettingsRow(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBg() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => CustomPaint(
        painter: _BgPainter(_pulseCtrl.value),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (_, __) => ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Color(0xFFFF6F00),
                Color(0xFFFFD600),
                Color(0xFFFF1744),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: Text(
              '🏎  TURBO RUSH',
              style: GoogleFonts.titanOne( // Playful chunky font
                fontSize: 46,
                color: Colors.white,
                letterSpacing: 4,
                shadows: [
                  Shadow(
                    color: const Color(0xFFFF6F00)
                        .withValues(alpha: 0.5 + _pulseCtrl.value * 0.4),
                    blurRadius: 24,
                  ),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(duration: 700.ms).slideY(begin: -0.4),
        Text(
          'ENDLESS HIGHWAY RACER',
          style: GoogleFonts.orbitron(
            fontSize: 10,
            color: const Color(0xFFFF8F00),
            letterSpacing: 5,
          ),
        ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildStatsBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _statChip('🏆', '$_highScore', 'BEST'),
        const SizedBox(width: 16),
        _statChip('🪙', '$_totalCoins', 'COINS'),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms);
  }

  Widget _statChip(String icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFBBDEFB), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.fredoka(
                      fontSize: 10,
                      color: Colors.blueGrey,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1)),
              Text(value,
                  style: GoogleFonts.fredoka(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFF6F00))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCarPreview() {
    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _selectedSkin.bodyColor
                .withValues(alpha: 0.5 + _pulseCtrl.value * 0.3),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: _selectedSkin.bodyColor.withValues(alpha: 0.15 + _pulseCtrl.value * 0.1),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Road strip
            Container(
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF90CAF9),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            // Car badge
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_selectedSkin.emoji, style: const TextStyle(fontSize: 48)),
                Text(
                  _selectedSkin.name,
                  style: GoogleFonts.orbitron(
                    fontSize: 12,
                    color: _selectedSkin.bodyColor,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 600.ms).scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildPlayBtn() {
    return GestureDetector(
      onTap: _startGame,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, __) => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFB300), Color(0xFFFF9100), Color(0xFFFF3D00)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF9100)
                    .withValues(alpha: 0.4 + _pulseCtrl.value * 0.3),
                blurRadius: 16 + _pulseCtrl.value * 8,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🏁', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Text(
                'GO RACE!',
                style: GoogleFonts.titanOne(
                  fontSize: 28,
                  color: Colors.white,
                  letterSpacing: 2,
                  shadows: const [
                    Shadow(color: Colors.black38, blurRadius: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 600.ms, duration: 500.ms)
        .scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildSecondaryBtns() {
    return Row(
      children: [
        Expanded(child: _secondaryBtn('🚗', 'GARAGE', _openGarage, const Color(0xFF7B1FA2))),
        const SizedBox(width: 12),
        Expanded(child: _secondaryBtn('🏆', 'SCORES', _openLeaderboard, const Color(0xFF1565C0))),
      ],
    ).animate().fadeIn(delay: 700.ms, duration: 500.ms);
  }

  Widget _secondaryBtn(String icon, String label, VoidCallback onTap, Color color) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ]
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.orbitron(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2)),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _toggleChip(
          SoundManager.instance.sfxOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          'SFX',
          SoundManager.instance.sfxOn,
          () async {
            await SoundManager.instance.toggleSfx();
            setState(() {});
          },
        ),
        const SizedBox(width: 12),
        _toggleChip(
          SoundManager.instance.musicOn ? Icons.music_note_rounded : Icons.music_off_rounded,
          'ENGINE',
          SoundManager.instance.musicOn,
          () async {
            await SoundManager.instance.toggleMusic();
            setState(() {});
          },
        ),
      ],
    ).animate().fadeIn(delay: 800.ms, duration: 500.ms);
  }

  Widget _toggleChip(IconData icon, String label, bool on, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: on
              ? const Color(0xFFFFE082)
              : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: on ? const Color(0xFFFFB300) : const Color(0xFFBBDEFB),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16,
                color: on ? const Color(0xFFFF6F00) : const Color(0xFF8899AA)),
            const SizedBox(width: 6),
            Text(label,
                style: GoogleFonts.orbitron(
                    fontSize: 9,
                    color: on ? const Color(0xFFFF6F00) : const Color(0xFF8899AA),
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

// ── Animated Background Painter ───────────────────────────────────────────────

class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Playful animated background elements
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
      
    // Floating clouds effect
    for (int i = 0; i < 4; i++) {
      final y = size.height * 0.15 + (i * size.height * 0.2);
      final x = (size.width * 0.5 + sin(t * pi * 2 + i) * size.width * 0.4) % size.width;
      
      canvas.drawCircle(Offset(x, y), 30, paint);
      canvas.drawCircle(Offset(x - 20, y + 10), 25, paint);
      canvas.drawCircle(Offset(x + 25, y + 5), 20, paint);
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => true;
}
