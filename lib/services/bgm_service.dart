import 'package:audioplayers/audioplayers.dart';

/// Mengelola musik latar (BGM) untuk layar utama MonDex dan layar Kuis.
class BgmService {
  BgmService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  static const String _mondexAsset = 'audio/loop_mondex.ogg';
  static const String _quizAsset = 'audio/loop_quiz.ogg';

  final AudioPlayer _player;
  Future<void> _pending = Future<void>.value();
  String? _requestedAsset;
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

  // Panggilan dari tab dan siklus aplikasi bisa datang sebelum pemutar siap.
  // Jalankan satu per satu agar perintah lama tidak menimpa pilihan terbaru.
  Future<void> _enqueue(Future<void> Function() action) {
    _pending = _pending.then((_) async {
      try {
        await action();
      } on Exception {
        // Kegagalan audio tidak boleh menghalangi perintah berikutnya.
      }
    });
    return _pending;
  }

  Future<void> _updateVolume() => _enqueue(() => _player.setVolume(_volume));

  Future<void> playMondex() => _playLoop(_mondexAsset);

  Future<void> playQuiz() => _playLoop(_quizAsset);

  Future<void> _playLoop(String assetPath) => _enqueue(() async {
    _requestedAsset = assetPath;
    if (!_isPausedByLifecycle) await _playRequested();
  });

  Future<void> _playRequested() async {
    final asset = _requestedAsset;
    if (asset == null) return;
    if (_currentAsset == asset) {
      if (_isPausedByLifecycle) await _player.resume();
      return;
    }

    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(_volume);
    await _player.play(AssetSource(asset));
    _currentAsset = asset;
  }

  Future<void> pause() => _enqueue(() async {
    if (_isPausedByLifecycle) return;
    if (_currentAsset != null) await _player.pause();
    _isPausedByLifecycle = true;
  });

  Future<void> resume() => _enqueue(() async {
    if (!_isPausedByLifecycle) return;
    await _playRequested();
    _isPausedByLifecycle = false;
  });

  Future<void> dispose() => _enqueue(() async {
    try {
      await _player.stop();
    } finally {
      await _player.dispose();
    }
  });
}
