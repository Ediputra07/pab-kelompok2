import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/app_language.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/providers/collection_provider.dart';
import 'package:flutter_app/screens/collection_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_app/widgets/pokemon_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'collection_store.dart';

void main() {
  const pikachu = PokemonSummary(id: 25, name: 'pikachu');
  const squirtle = PokemonSummary(id: 7, name: 'squirtle');
  late CollectionStore store;
  late CollectionProvider collection;
  late PokeApiService api;
  PokemonSummary? opened;
  var attempts = 0;
  var offline = false;
  var openList = false;

  setUp(() async {
    store = CollectionStore();
    opened = null;
    openList = false;
    offline = false;
    attempts = 0;
    collection = CollectionProvider();
    await collection.loadCollection();
    api = PokeApiService(
      client: MockClient((request) async {
        attempts++;
        if (offline) return http.Response('offline', 503);
        if (request.url.queryParameters['limit'] == '150') {
          return http.Response(
            jsonEncode({
              'results': [
                {'name': 'pikachu', 'url': '/pokemon-species/25/'},
              ],
            }),
            200,
          );
        }
        if (request.url.path.contains('/type/')) {
          final ids = request.url.path.endsWith('/water') ? [7, 25] : [25];
          return http.Response(
            jsonEncode({
              'pokemon': [
                for (final id in ids)
                  {
                    'pokemon': {'name': 'test', 'url': '/pokemon/$id/'},
                  },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'count': 150, 'results': []}), 200);
      }),
    );
    addTearDown(collection.dispose);
    addTearDown(api.dispose);
  });

  Widget screen({bool active = true, CollectionProvider? source}) {
    return ChangeNotifierProvider.value(
      value: source ?? collection,
      child: MaterialApp(
        home: CollectionScreen(
          apiService: api,
          isActive: active,
          onOpenMondex: () => openList = true,
          onPokemonTap: (pokemon) => opened = pokemon,
        ),
      ),
    );
  }

  testWidgets('penyimpanan gagal dibaca: coba lagi memulihkan kartu lama', (
    tester,
  ) async {
    await collection.toggleOwned(pikachu);
    SharedPreferences.resetStatic();
    store.failReads = true;
    final provider = CollectionProvider();
    addTearDown(provider.dispose);
    await provider.loadCollection();
    await tester.pumpWidget(screen(source: provider));
    await tester.pumpAndSettle();

    expect(find.text('Koleksi di perangkat ini gagal dimuat.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.pumpWidget(
      LanguageScope(
        code: 'en',
        onChange: (_) {},
        child: screen(source: provider),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load the collection on this device.'),
      findsOneWidget,
    );
    store.failReads = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets(
    'gagal menghapus dari koleksi menampilkan pesan dan bisa dicoba lagi',
    (tester) async {
      await collection.toggleOwned(pikachu);
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      store.failNextWrite = true;
      await tester.longPress(find.text('Pikachu'));
      await tester.pumpAndSettle();

      expect(find.text('Koleksi gagal disimpan. Coba lagi.'), findsOneWidget);
      expect(find.text('Pikachu'), findsOneWidget);
      await tester.longPress(find.text('Pikachu'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonCard), findsNothing);
    },
  );

  testWidgets('dua tipe di koleksi bisa dipilih dan dilepas langsung', (
    tester,
  ) async {
    await collection.toggleOwned(pikachu);
    await collection.toggleFavorite(squirtle);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Air').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listrik').first);
    await tester.pumpAndSettle();
    expect(find.text('Air + Listrik'), findsOneWidget);
    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('Squirtle'), findsNothing);
    await tester.tap(find.text('Listrik').first);
    await tester.pumpAndSettle();
    expect(find.text('Squirtle'), findsOneWidget);
  });

  testWidgets('progres memakai jumlah dari halaman yang sudah dimuat', (
    tester,
  ) async {
    await api.fetchPage();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(find.text('0 dari 150 spesies dimiliki'), findsOneWidget);
    expect(attempts, 1);
  });

  testWidgets(
    'semua unik, progres hanya menghitung yang dimiliki, filter dan Detail',
    (tester) async {
      await collection.toggleOwned(pikachu);
      await collection.toggleFavorite(pikachu);
      await collection.toggleFavorite(squirtle);
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      expect(find.byType(PokemonCard), findsNWidgets(2));
      expect(find.text('1 dari 150 spesies dimiliki'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        1 / 150,
      );
      await tester.tap(find.text('Dimiliki'));
      await tester.pumpAndSettle();
      expect(find.text('Pikachu'), findsOneWidget);
      expect(find.text('Squirtle'), findsNothing);
      await tester.tap(find.text('Pikachu'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(opened, pikachu);
      await tester.longPress(find.text('Pikachu'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonCard), findsNothing);
      expect(find.text('0 dari 150 spesies dimiliki'), findsOneWidget);
      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonCard), findsNWidgets(2));
      await tester.tap(find.text('Squirtle'));
      await tester.pump(kDoubleTapMinTime);
      await tester.tap(find.text('Squirtle'));
      await tester.pumpAndSettle();
      expect(find.text('Squirtle'), findsNothing);
      expect(opened, pikachu);
      expect(attempts, 1);
      final reloaded = CollectionProvider();
      addTearDown(reloaded.dispose);
      await reloaded.loadCollection();
      expect(reloaded.owned, isEmpty);
      expect(reloaded.favorites, [pikachu]);
    },
  );

  testWidgets(
    'koleksi lokal tetap terlihat saat offline, progres dapat dicoba lagi',
    (tester) async {
      await collection.toggleOwned(pikachu);
      offline = true;
      await tester.pumpWidget(screen(active: false));
      expect(attempts, 0);
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      expect(find.text('Pikachu'), findsOneWidget);
      expect(find.text('1 spesies dimiliki'), findsOneWidget);
      expect(attempts, 1);
      offline = false;
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 150 spesies dimiliki'), findsOneWidget);
      expect(attempts, 2);
      expect(find.text('Pikachu'), findsOneWidget);
    },
  );

  testWidgets('koleksi kosong di HP kecil punya pintasan ke daftar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(find.textContaining('Koleksi masih kosong'), findsOneWidget);
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada favorit'), findsOneWidget);
    final search = find.byIcon(Icons.search);
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();
    await tester.tap(search);
    expect(openList, isTrue);
  });
}
