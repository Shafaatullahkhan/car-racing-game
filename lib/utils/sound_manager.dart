import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundManager {
  static final SoundManager instance = SoundManager._();
  SoundManager._();

  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _engine = AudioPlayer();
  final AudioPlayer _bgm = AudioPlayer();

  bool _sfxOn = true;
  bool _musicOn = true;

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _sfxOn = p.getBool('sfx') ?? true;
    _musicOn = p.getBool('music') ?? true;
  }

  bool get sfxOn => _sfxOn;
  bool get musicOn => _musicOn;

  Future<void> toggleSfx() async {
    _sfxOn = !_sfxOn;
    final p = await SharedPreferences.getInstance();
    await p.setBool('sfx', _sfxOn);
  }

  Future<void> toggleMusic() async {
    _musicOn = !_musicOn;
    final p = await SharedPreferences.getInstance();
    await p.setBool('music', _musicOn);
    if (!_musicOn) {
      await _engine.stop();
      await _bgm.stop();
    }
  }

  Future<void> _play(String asset) async {
    if (!_sfxOn) return;
    try {
      await _sfx.play(AssetSource('audio/$asset'));
    } catch (_) {}
  }

  Future<void> playCoin() => _play('coin.mp3');
  Future<void> playTurbo() => _play('turbo.mp3');
  Future<void> playCrash() => _play('crash.mp3');
  Future<void> playClick() => _play('click.mp3');
  Future<void> playNewRecord() => _play('new_record.mp3');
  Future<void> playCountdown() => _play('countdown.mp3');
  Future<void> playShield() => _play('shield.mp3');

  Future<void> startEngine() async {
    if (!_musicOn) return;
    try {
      await _engine.setReleaseMode(ReleaseMode.loop);
      await _engine.setVolume(0.25);
      await _engine.play(AssetSource('audio/engine.mp3'));
    } catch (_) {}
  }

  Future<void> startBgm() async {
    if (!_musicOn) return;
    try {
      await _bgm.setReleaseMode(ReleaseMode.loop);
      await _bgm.setVolume(0.4);
      await _bgm.play(AssetSource('audio/car racing.mp3'));
    } catch (_) {}
  }

  Future<void> stopEngine() async => _engine.stop();
  Future<void> pauseEngine() async => _engine.pause();
  Future<void> resumeEngine() async {
    if (_musicOn) await _engine.resume();
  }

  Future<void> stopBgm() async => _bgm.stop();
  Future<void> pauseBgm() async => _bgm.pause();
  Future<void> resumeBgm() async {
    if (_musicOn) await _bgm.resume();
  }

  void dispose() {
    _sfx.dispose();
    _engine.dispose();
    _bgm.dispose();
  }
}
