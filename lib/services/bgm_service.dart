import 'package:audioplayers/audioplayers.dart';

/// Mengelola musik latar (BGM) untuk layar utama MonDex dan layar Kuis.
class BgmService {
  BgmService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  static const String _mondexAsset = 'audio/backsound_mondex.mp3';
  static const String _quizAsset = 'audio/bakcsound_quiz.mp3';

  final AudioPlayer _player;
  String? _currentAsset;
  bool _isPausedByLifecycle = false;

  Future<void> playMondex() => _playLoop(_mondexAsset);

  Future<void> playQuiz() => _playLoop(_quizAsset);

  Future<void> _playLoop(String assetPath) async {
    if (_currentAsset == assetPath && !_isPausedByLifecycle) return;
    _currentAsset = assetPath;
    _isPausedByLifecycle = false;

    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.4);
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
