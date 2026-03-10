import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/game_config.dart';
import '../utils/game_data_manager.dart';
import '../utils/sound_manager.dart';

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});
  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  List<String> _unlocked = ['classic_red'];
  String _selected = 'classic_red';
  int _coins = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unlocked = await GameDataManager.instance.getUnlockedSkins();
    final selected = await GameDataManager.instance.getSelectedSkin();
    final coins = await GameDataManager.instance.getTotalCoins();
    setState(() {
      _unlocked = unlocked;
      _selected = selected;
      _coins = coins;
    });
  }

  Future<void> _selectSkin(CarSkin skin) async {
    if (!_unlocked.contains(skin.id)) return;
    await GameDataManager.instance.setSelectedSkin(skin.id);
    await SoundManager.instance.playClick();
    setState(() => _selected = skin.id);
  }

  Future<void> _unlockSkin(CarSkin skin) async {
    if (_coins < skin.unlockCoins) {
      _showNotEnoughCoins();
      return;
    }
    final ok = await GameDataManager.instance.spendCoins(skin.unlockCoins);
    if (!ok) { _showNotEnoughCoins(); return; }
    await GameDataManager.instance.unlockSkin(skin.id);
    await SoundManager.instance.playNewRecord();
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${skin.emoji} ${skin.name} unlocked!',
            style: GoogleFonts.orbitron(color: Colors.white)),
        backgroundColor: skin.bodyColor,
        duration: const Duration(seconds: 2),
      ));
    }
  }

  void _showNotEnoughCoins() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Not enough coins! 🪙',
          style: GoogleFonts.orbitron(color: Colors.white)),
      backgroundColor: const Color(0xFFB71C1C),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD), // Light bright blue
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.blue.withValues(alpha: 0.2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.blueAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('GARAGE',
            style: GoogleFonts.titanOne(
                fontSize: 22,
                color: const Color(0xFFFF9100),
                letterSpacing: 2)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Text('🪙', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 4),
                Text('$_coins',
                    style: GoogleFonts.orbitron(
                        fontSize: 16,
                        color: const Color(0xFFFFD700),
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: GameConfig.carSkins.length,
          itemBuilder: (_, i) {
            final skin = GameConfig.carSkins[i];
            final isUnlocked = _unlocked.contains(skin.id);
            final isSelected = _selected == skin.id;
            return _SkinCard(
              skin: skin,
              isUnlocked: isUnlocked,
              isSelected: isSelected,
              onTap: () => isUnlocked ? _selectSkin(skin) : _unlockSkin(skin),
            ).animate().fadeIn(delay: Duration(milliseconds: i * 80), duration: 400.ms)
             .scale(begin: const Offset(0.8, 0.8), delay: Duration(milliseconds: i * 80));
          },
        ),
      ),
    );
  }
}

class _SkinCard extends StatelessWidget {
  final CarSkin skin;
  final bool isUnlocked;
  final bool isSelected;
  final VoidCallback onTap;

  const _SkinCard({
    required this.skin,
    required this.isUnlocked,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? skin.bodyColor
                : isUnlocked
                    ? const Color(0xFFBBDEFB)
                    : const Color(0xFFE0E0E0),
            width: isSelected ? 4 : 2,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: skin.bodyColor.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))]
              : [BoxShadow(color: Colors.blue.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Car emoji
                  Text(skin.emoji, style: const TextStyle(fontSize: 52)),
                  const SizedBox(height: 8),
                  Text(
                    skin.name,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isUnlocked ? skin.bodyColor : Colors.grey,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!isUnlocked)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text('${skin.unlockCoins}',
                            style: GoogleFonts.orbitron(
                                fontSize: 13,
                                color: const Color(0xFFFFD700),
                                fontWeight: FontWeight.bold)),
                      ],
                    )
                  else if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: skin.bodyColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: skin.bodyColor),
                      ),
                      child: Text('SELECTED',
                          style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: skin.bodyColor,
                              letterSpacing: 1)),
                    )
                  else
                    Text('TAP TO SELECT',
                        style: GoogleFonts.fredoka(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueGrey,
                            letterSpacing: 1)),
                ],
              ),
            ),
            if (!isUnlocked)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_rounded, size: 16, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
