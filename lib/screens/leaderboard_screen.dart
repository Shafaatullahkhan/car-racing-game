import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/game_data_manager.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await GameDataManager.instance.getAllStats();
    setState(() => _stats = s);
  }

  @override
  Widget build(BuildContext context) {
    final scores = (_stats['leaderboard'] as List<int>? ?? []);
    final medals = ['🥇', '🥈', '🥉'];

    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.blue.withValues(alpha: 0.2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.blueAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('LEADERBOARD',
            style: GoogleFonts.titanOne(
                fontSize: 22,
                color: const Color(0xFFFF9100),
                letterSpacing: 2)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Stats summary
            _buildSummary(),
            const SizedBox(height: 24),
            // Top scores
            Text('TOP SCORES',
                style: GoogleFonts.titanOne(
                    fontSize: 18,
                    color: Colors.blueGrey,
                    letterSpacing: 2)),
            const SizedBox(height: 12),
            if (scores.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  children: [
                    const Text('🏁', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text('No races yet!\nStart driving!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.fredoka(
                            fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ],
                ),
              )
            else
              ...scores.asMap().entries.map((e) {
                final rank = e.key + 1;
                final score = e.value;
                final isTop3 = rank <= 3;
                return _ScoreRow(
                  rank: rank,
                  score: score,
                  medal: rank <= 3 ? medals[rank - 1] : null,
                  isTop3: isTop3,
                ).animate().fadeIn(
                    delay: Duration(milliseconds: rank * 60), duration: 400.ms)
                 .slideX(begin: 0.2, delay: Duration(milliseconds: rank * 60));
              }),
            const SizedBox(height: 24),
            // Reset
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: Colors.white,
                    title: Text('Reset All Data?',
                        style: GoogleFonts.fredoka(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                    content: Text('This will clear all scores and coins.',
                        style: GoogleFonts.fredoka(
                            fontSize: 14, color: Colors.grey)),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text('Cancel', style: GoogleFonts.fredoka(fontWeight: FontWeight.bold))),
                      TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text('Reset',
                              style: GoogleFonts.fredoka(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFFF4466)))),
                    ],
                  ),
                );
                if (confirm == true) {
                  await GameDataManager.instance.resetAll();
                  _load();
                }
              },
              child: Text('Reset All Data',
                  style: GoogleFonts.fredoka(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    final items = [
      ['🏆', 'BEST', '${_stats['highScore'] ?? 0}'],
      ['🎮', 'GAMES', '${_stats['totalGames'] ?? 0}'],
      ['📏', 'BEST\nDIST', '${_stats['bestDistance'] ?? 0}m'],
      ['🪙', 'COINS', '${_stats['totalCoins'] ?? 0}'],
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade100, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((i) => Column(
          children: [
            Text(i[0], style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(i[1],
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                    fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
            Text(i[2],
                style: GoogleFonts.titanOne(
                    fontSize: 18,
                    color: const Color(0xFFFF9100))),
          ],
        )).toList(),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final int rank;
  final int score;
  final String? medal;
  final bool isTop3;

  const _ScoreRow({
    required this.rank,
    required this.score,
    this.medal,
    required this.isTop3,
  });

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFFD700),
      const Color(0xFFB0BEC5),
      const Color(0xFFCD7F32),
    ];
    final color = isTop3 ? colors[rank - 1] : Colors.blueGrey;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTop3 ? color.withValues(alpha: 0.6) : Colors.blue.shade50,
          width: 2,
        ),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: medal != null
                ? Text(medal!, style: const TextStyle(fontSize: 24))
                : Text('#$rank',
                    style: GoogleFonts.fredoka(
                        fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('RACE $rank',
                style: GoogleFonts.fredoka(
                    fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1)),
          ),
          Text('$score',
              style: GoogleFonts.titanOne(
                  fontSize: 22,
                  color: color)),
        ],
      ),
    );
  }
}
