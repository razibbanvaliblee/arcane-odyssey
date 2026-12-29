import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AudioService extends ChangeNotifier {
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _revealPlayer = AudioPlayer();
  final AudioPlayer _uiPlayer = AudioPlayer();

  static const String _bgmEnabledKey = 'audio_bgm_enabled';
  static const String _sfxEnabledKey = 'audio_sfx_enabled';
  static const String _bgmVolumeKey = 'audio_bgm_volume';
  static const String _sfxVolumeKey = 'audio_sfx_volume';

  static const String _mainTheme = 'audio/bgm/main_theme.mp3';

  bool _bgmEnabled = true;
  bool _sfxEnabled = true;

  double _bgmVolume = 0.35;
  double _sfxVolume = 0.70;

  bool _bgmStarted = false;
  bool _initialized = false;

  bool get bgmEnabled => _bgmEnabled;
  bool get sfxEnabled => _sfxEnabled;

  double get bgmVolume => _bgmVolume;
  double get sfxVolume => _sfxVolume;

  Future<void> initialize() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();

    _bgmEnabled = prefs.getBool(_bgmEnabledKey) ?? true;
    _sfxEnabled = prefs.getBool(_sfxEnabledKey) ?? true;

    _bgmVolume = prefs.getDouble(_bgmVolumeKey) ?? 0.35;
    _sfxVolume = prefs.getDouble(_sfxVolumeKey) ?? 0.70;

    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(_bgmVolume);
    await _sfxPlayer.setVolume(_sfxVolume);
    await _revealPlayer.setVolume(_sfxVolume);
    await _uiPlayer.setVolume(_sfxVolume);
    _initialized = true;
  }

  Future<void> playBgm() async {
    if (!_initialized || !_bgmEnabled) return;

    if (_bgmStarted) {
      await _bgmPlayer.resume();
      return;
    }

    await _bgmPlayer.play(AssetSource(_mainTheme));
    _bgmStarted = true;
  }

  Future<void> pauseBgm() async {
    if (!_bgmStarted) return;
    await _bgmPlayer.pause();
  }

  Future<void> resumeBgm() async {
    if (!_initialized || !_bgmEnabled || !_bgmStarted) return;
    await _bgmPlayer.resume();
  }

  Future<void> setBgmEnabled(bool enabled) async {
    _bgmEnabled = enabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_bgmEnabledKey, enabled);

    if (enabled) {
      await playBgm();
    } else {
      await pauseBgm();
    }
  }

  Future<void> setSfxEnabled(bool enabled) async {
    _sfxEnabled = enabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sfxEnabledKey, enabled);

    if (!enabled) {
      await _sfxPlayer.stop();
      await _revealPlayer.stop();
      await _uiPlayer.stop();
    }
  }

  Future<void> setBgmVolume(double volume) async {
    _bgmVolume = volume.clamp(0.0, 1.0);

    await _bgmPlayer.setVolume(_bgmVolume);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_bgmVolumeKey, _bgmVolume);
  }

  Future<void> setSfxVolume(double volume) async {
    _sfxVolume = volume.clamp(0.0, 1.0);

    await _sfxPlayer.setVolume(_sfxVolume);
    await _revealPlayer.setVolume(_sfxVolume);
    await _uiPlayer.setVolume(_sfxVolume);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_sfxVolumeKey, _sfxVolume);
  }

  Future<void> playSfx(String assetPath) async {
    if (!_initialized || !_sfxEnabled) return;

    await _sfxPlayer.play(AssetSource(assetPath), volume: _sfxVolume);
  }

  Future<void> playRevealSfx(String assetPath) async {
    if (!_initialized || !_sfxEnabled) return;

    await _revealPlayer.play(AssetSource(assetPath), volume: _sfxVolume);
  }

  @override
  Future<void> dispose() async {
    await _bgmPlayer.dispose();
    await _sfxPlayer.dispose();
    await _revealPlayer.dispose();
    await _uiPlayer.dispose();

    _initialized = false;
    super.dispose();
  }

  Future<void> playUiSfx(String assetPath) async {
    if (!_initialized || !_sfxEnabled) return;

    await _uiPlayer.play(AssetSource(assetPath), volume: _sfxVolume);
  }
}
