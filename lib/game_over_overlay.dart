import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'utils/game_data_manager.dart';

class GameOverOverlay extends StatefulWidget {
  final int score;
  final int coins;
  final int meters;
  final bool isNewRecord;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const GameOverOverlay({
    super.key,
    required this.score,
    required this.coins,
    required this.meters,
    required this.isNewRecord,
    required this.onRestart,
    required this.onHome,
  });

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hs = await GameDataManager.instance.getHighScore();
    if (mounted) setState(() => _highScore = hs);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withValues(alpha: 0.85),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Crash emoji
              const Text('💥', style: TextStyle(fontSize: 60))
                  .animate()
                  .scale(begin: const Offset(0, 0), duration: 500.ms, curve: Curves.elasticOut),

              const SizedBox(height: 8),

              Text('CRASHED!',
                  style: GoogleFonts.titanOne(
                    fontSize: 48,
                    color: const Color(0xFFFF3D00),
                    letterSpacing: 4,
                    shadows: const [
                      Shadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ))
                  .animate()
                  .fadeIn(delay: 200.ms)
                  .slideY(begin: 0.3),

              const SizedBox(height: 20),

              // Score card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: widget.isNewRecord
                        ? const Color(0xFFFFB300)
                        : const Color(0xFFBBDEFB),
                    width: widget.isNewRecord ? 4 : 2,
                  ),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 8))],
                ),
                child: Column(
                  children: [
                    if (widget.isNewRecord)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Text('NEW RECORD!',
                              style: GoogleFonts.titanOne(
                                  fontSize: 16,
                                  color: const Color(0xFFFF9100),
                                  letterSpacing: 2)),
                        ],
                      ).animate(onPlay: (c) => c.repeat(reverse: true))
                          .shimmer(duration: 900.ms, color: const Color(0xFFFFD700)),

                    if (widget.isNewRecord) const SizedBox(height: 12),

                    // Score
                    Text('SCORE',
                        style: GoogleFonts.fredoka(
                            fontSize: 14, color: Colors.blueGrey, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    Text('${widget.score}',
                        style: GoogleFonts.titanOne(
                            fontSize: 56, color: const Color(0xFFFF6F00)))
                        .animate().fadeIn(delay: 400.ms)
                        .scale(begin: const Offset(0.5, 0.5), delay: 400.ms, curve: Curves.elasticOut),

                    const Divider(color: Color(0xFFE3F2FD), height: 32, thickness: 2),

                    // Stats row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem('🪙', '${widget.coins}', 'COINS'),
                        _statItem('📏', '${widget.meters}m', 'DIST'),
                        _statItem('🏆', '$_highScore', 'BEST'),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.2),

              const SizedBox(height: 24),

              // Play again
              GestureDetector(
                onTap: widget.onRestart,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFB300), Color(0xFFFF9100), Color(0xFFFF3D00)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9100).withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 6)
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🏎', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Text('RACE AGAIN',
                          style: GoogleFonts.titanOne(
                              fontSize: 26,
                              color: Colors.white,
                              letterSpacing: 2)),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),

              const SizedBox(height: 12),

              GestureDetector(
                onTap: widget.onHome,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blue.shade100, width: 2),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))]
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.home_rounded, color: Colors.blueAccent, size: 22),
                      const SizedBox(width: 10),
                      Text('MAIN MENU',
                          style: GoogleFonts.fredoka(
                              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1)),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 700.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String icon, String value, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.fredoka(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        Text(label,
            style: GoogleFonts.fredoka(
                fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
      ],
    );
  }
}
