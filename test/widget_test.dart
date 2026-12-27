import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/providers/collection_provider.dart';
import 'package:flutter_app/screens/collection_screen.dart';
import 'package:flutter_app/screens/detail/pokemon_detail_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/pokemon_list_screen.dart';
import 'package:flutter_app/screens/quiz_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_app/widgets/empty_view.dart';
import 'package:flutter_app/widgets/error_view.dart';
import 'package:flutter_app/widgets/loading_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _jsonResponse(Object body) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  testWidgets('Beranda: muat, gagal, coba lagi, lalu rekomendasi kosong', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var calls = 0;
    final api = PokeApiService(
      client: MockClient((request) async {
        calls++;
        if (calls == 1) return http.Response('Server Error', 500);
        return _jsonResponse({'count': 0, 'results': []});
      }),
    );
    addTearDown(api.dispose);
    final collection = CollectionProvider();
    addTearDown(collection.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: collection,
        child: MaterialApp(
          home: HomeScreen(
            apiService: api,
            onOpenCollection: () {},
            onOpenMondex: () {},
          ),
        ),
      ),
    );
    expect(find.byType(LoadingView), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.byType(ErrorView), findsNothing);
    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('Belum ada rekomendasi.'), findsOneWidget);
  });

  testWidgets(
    'Navigasi 4 tab (Beranda, Mondéx, Koleksi, Kuis) dan push ke Detail',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      final client = MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/v2/pokemon/1') {
          return _jsonResponse({
            'id': 1,
            'name': 'bulbasaur',
            'height': 7,
            'weight': 69,
            'types': [
              {
                'slot': 1,
                'type': {'name': 'grass'},
              },
            ],
            'stats': [
              {
                'base_stat': 45,
                'stat': {'name': 'hp'},
              },
            ],
            'abilities': [
              {
                'is_hidden': false,
                'ability': {'name': 'overgrow'},
              },
            ],
            'sprites': {'other': {}},
            'cries': {},
          });
        }
        if (path == '/api/v2/pokemon-species/1') {
          return _jsonResponse({
            'id': 1,
            'flavor_text_entries': [],
            'genera': [],
            'evolution_chain': null,
            'is_legendary': false,
            'is_mythical': false,
          });
        }
        return _jsonResponse({
          'count': 1,
          'results': [
            {
              'name': 'bulbasaur',
              'url': 'https://pokeapi.co/api/v2/pokemon-species/1/',
            },
          ],
        });
      });
      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(MyApp(apiService: api));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle();

      // Tab awal: Beranda.
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        tester.element(find.byType(HomeScreen)).read<CollectionProvider>(),
        isA<CollectionProvider>(),
      );
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Mondéx'), findsOneWidget);
      expect(find.text('Koleksi'), findsOneWidget);
      expect(find.text('Kuis'), findsOneWidget);

      // Pindah ke tab Mondéx dan cek PokemonListScreen + item tampil.
      await tester.tap(find.text('Mondéx'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonListScreen), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      // Ketuk kartu Bulbasaur untuk membuka layar Detail.
      await tester.tap(find.text('Bulbasaur'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsOneWidget);
      expect(find.text('#001'), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      // Kembali dari Detail ke daftar Mondéx.
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsNothing);
      expect(find.byType(PokemonListScreen), findsOneWidget);

      await tester.longPress(find.text('Bulbasaur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Koleksi'));
      await tester.pumpAndSettle();
      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      await tester.tap(find.text('Kuis'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizScreen), findsOneWidget);
      await tester.tap(find.text('Mulai Kuis'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Data belum cukup'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    },
  );
}
