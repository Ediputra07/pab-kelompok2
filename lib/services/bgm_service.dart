import 'package:audioplayers/audioplayers.dart';

/// Mengelola musik latar (BGM) untuk layar utama MonDex dan layar Kuis.
class BgmService {
  BgmService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  static const String _mondexAsset = 'audio/backsound_mondex.mp3';
  static const String _quizAsset = 'audio/bakcsound_quiz.mp3';

  final AudioPlayer _player;
  String? _currentAsset;
  bool _isPausedByLifecycle = false;
  int _activeCries = 0;
  double get _volume => _activeCries > 0 ? 0.08 : 0.4;

  Future<void> beginCry() async {
    _activeCries++;
    if (_activeCries == 1) await _updateVolume();
  }

  Future<void> endCry() async {
    if (_activeCries == 0) return;
    _activeCries--;
    if (_activeCries == 0) await _updateVolume();
  }

  Future<void> _updateVolume() async {
    try {
      await _player.setVolume(_volume);
    } catch (_) {
      // Suara Pokémon tetap bisa diputar jika volume musik gagal diubah.
    }
  }

  Future<void> playMondex() => _playLoop(_mondexAsset);

  Future<void> playQuiz() => _playLoop(_quizAsset);

  Future<void> _playLoop(String assetPath) async {
    if (_currentAsset == assetPath && !_isPausedByLifecycle) return;
    _currentAsset = assetPath;
    _isPausedByLifecycle = false;

    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_volume);
      await _player.play(AssetSource(assetPath));
    } catch (_) {
      // Abaikan error platform channel saat pengujian (widget test) atau perangkat tanpa audio.
    }
  }

  Future<void> pause() async {
    if (_currentAsset == null) return;
    _isPausedByLifecycle = true;
    try {
      await _player.pause();
    } catch (_) {}
  }

  Future<void> resume() async {
    if (!_isPausedByLifecycle || _currentAsset == null) return;
    _isPausedByLifecycle = false;
    try {
      await _player.resume();
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _player.stop();
      await _player.dispose();
    } catch (_) {}
  }
}
