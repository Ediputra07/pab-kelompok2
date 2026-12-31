import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_app/services/bgm_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestPlayer extends Fake implements AudioPlayer {
  final calls = <String>[];
  final volumes = <double>[];
  bool failPlay = false;
  bool failResume = false;
  Completer<void>? firstPlay;

  @override
  Future<void> setReleaseMode(ReleaseMode mode) async {
    expect(mode, ReleaseMode.loop);
  }

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    final asset = (source as AssetSource).path;
    calls.add(asset);
    if (failPlay) throw Exception('Audio belum siap');
    if (calls.length == 1) await firstPlay?.future;
  }

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async {
    calls.add('resume');
    if (failResume) throw Exception('Gagal melanjutkan musik');
  }
}

void main() {
  late _TestPlayer player;
  late BgmService music;
  setUp(() {
    player = _TestPlayer();
    music = BgmService(player: player);
  });

  test('pilihan saat aplikasi dijeda baru diputar setelah kembali', () async {
    await music.playMondex();
    await music.pause();
    await music.playQuiz();
    expect(player.calls, ['audio/loop_mondex.ogg', 'pause']);
    await music.resume();
    expect(player.calls, [
      'audio/loop_mondex.ogg',
      'pause',
      'audio/loop_quiz.ogg',
    ]);
  });

  test('kembali ke aplikasi mencoba ulang musik awal yang gagal', () async {
    player.failPlay = true;
    await music.playMondex();
    await music.pause();
    player.failPlay = false;
    await music.resume();
    expect(player.calls, ['audio/loop_mondex.ogg', 'audio/loop_mondex.ogg']);
  });

  test(
    'musik yang gagal bisa dicoba lagi tanpa mengulang lagu yang sudah aktif',
    () async {
      player.failPlay = true;
      await music.playQuiz();
      player.failPlay = false;
      await music.playQuiz();
      await music.playQuiz();
      expect(player.calls, ['audio/loop_quiz.ogg', 'audio/loop_quiz.ogg']);
    },
  );

  test('jeda dan ganti tab menunggu pemutaran sebelumnya selesai', () async {
    final gate = Completer<void>();
    player.firstPlay = gate;
    final start = music.playMondex();
    await Future<void>.delayed(Duration.zero);
    final quiz = music.playQuiz();
    final pause = music.pause();
    await Future<void>.delayed(Duration.zero);
    final before = List.of(player.calls);
    gate.complete();
    await Future.wait([start, quiz, pause]);
    expect(before, ['audio/loop_mondex.ogg']);
    expect(player.calls, [
      'audio/loop_mondex.ogg',
      'audio/loop_quiz.ogg',
      'pause',
    ]);
  });

  test(
    'resume yang gagal masih bisa diulang tanpa memutar ulang lagu',
    () async {
      await music.playQuiz();
      await music.pause();
      player.failResume = true;
      await music.resume();
      player.failResume = false;
      await music.resume();
      await music.resume();
      expect(player.calls, [
        'audio/loop_quiz.ogg',
        'pause',
        'resume',
        'resume',
      ]);
    },
  );

  test('musik kuis tetap pelan sampai semua suara Pokémon selesai', () async {
    await music.playMondex();
    await music.beginCry();
    await music.beginCry();
    await music.playQuiz();
    await music.endCry();
    expect(player.volumes.last, 0.08);
    await music.endCry();
    expect(player.volumes, [0.4, 0.08, 0.08, 0.4]);
  });
}
