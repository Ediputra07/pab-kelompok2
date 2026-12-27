import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/screens/quiz_screen.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestImageProvider extends ImageProvider<TestImageProvider> {
  TestImageProvider(this.image);
  final ui.Image image;
  final _result = Completer<ImageInfo>();

  void fail() => _result.completeError(Exception('Offline'));

  void complete() => _result.complete(ImageInfo(image: image.clone()));

  @override
  Future<TestImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    TestImageProvider key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_result.future);
}

class QuizApi extends PokeApiService {
  int calls = 0;
  @override
  Future<List<PokemonSummary>> fetchAllSpecies() async {
    if (++calls == 1) throw const PokeApiException('Luring');
    return List.generate(
      10,
      (n) => PokemonSummary(id: n + 1, name: 'spesies${n + 1}'),
    );
  }
}

void main() {
  testWidgets('Kuis 10 soal dari error sampai main lagi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final api = QuizApi();
    late String currentUrl;
    final images = <String, TestImageProvider>{};
    final pixel = await tester.runAsync(
      () => createTestImage(width: 4, height: 4),
    );
    addTearDown(api.dispose);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(
          apiService: api,
          onOpenMondex: () {},
          questionImage: (url) {
            currentUrl = url;
            return images.putIfAbsent(url, () => TestImageProvider(pixel!));
          },
        ),
      ),
    );
    Future<void> tekan(Finder button) async {
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    await tekan(find.text('Mulai Kuis'));
    await tekan(find.text('Coba lagi'));
    final seen = <int>{};
    for (var i = 1; i <= 10; i++) {
      expect(find.text('Soal $i / 10'), findsOneWidget);
      var provider = images[currentUrl]!;
      final id = int.parse(
        Uri.parse(currentUrl).pathSegments.last.split('.').first,
      );
      expect(seen.add(id), isTrue);
      final options = find.textContaining(RegExp(r'^Spesies\d+$'));
      expect(options, findsNWidgets(4));
      final correct = find.text('Spesies$id');
      expect(correct, findsOneWidget);
      await tekan(correct);
      expect(find.text('Skor: ${i - 1}'), findsOneWidget);
      if (i == 1) {
        provider.fail();
        await tester.pump();
        await tester.pump();
        await tekan(correct);
        expect(find.text('Skor: 0'), findsOneWidget);
        images.remove(currentUrl);
        await tekan(find.text('Muat ulang gambar'));
        provider = images[currentUrl]!;
      }
      provider.complete();
      await tester.pump();
      await tester.pump();
      await tekan(correct);
      await tekan(correct);
      expect(find.text('Skor: $i'), findsOneWidget);
      await tekan(find.text(i < 10 ? 'Soal Berikutnya' : 'Lihat Hasil'));
    }
    expect(find.text('Kuis Selesai!'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    await tekan(find.text('Pengaturan kuis'));
    await tekan(find.text('Riwayat skor'));
    expect(find.textContaining('10/10'), findsOneWidget);
    await tekan(find.text('Nomor'));
    await tekan(find.text('Sulit'));
    await tekan(find.text('Mulai Kuis'));
    expect(find.textContaining(RegExp(r'^#\d+$')), findsNWidgets(6));
    expect(find.textContaining(RegExp(r'^Spesies\d+$')), findsOneWidget);

    expect(find.text('Skor: 0'), findsOneWidget);
    expect(find.text('Soal 1 / 10'), findsOneWidget);
    expect(api.calls, 2);
  });
}
