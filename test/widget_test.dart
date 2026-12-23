import 'dart:convert';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/collection_screen.dart';
import 'package:flutter_app/screens/detail/pokemon_detail_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/pokemon_list_screen.dart';
import 'package:flutter_app/screens/quiz_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _jsonResponse(Object body) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  testWidgets(
    'Navigasi 4 tab Figma (Home, Mondex, Collection, Quiz) dan push ke Detail',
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
      await tester.pumpAndSettle();

      // Tab awal: Home.
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Mondex'), findsOneWidget);
      expect(find.text('Collection'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);

      // Pindah ke tab Mondex dan cek PokemonListScreen + item tampil.
      await tester.tap(find.text('Mondex'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonListScreen), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      // Ketuk kartu Bulbasaur untuk membuka layar Detail.
      await tester.tap(find.text('Bulbasaur'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsOneWidget);
      expect(find.text('#001'), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      // Kembali dari Detail ke daftar Mondex.
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsNothing);
      expect(find.byType(PokemonListScreen), findsOneWidget);

      // Pindah ke tab Collection dan Quiz.
      await tester.tap(find.text('Collection'));
      await tester.pumpAndSettle();
      expect(find.byType(CollectionScreen), findsOneWidget);

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizScreen), findsOneWidget);
    },
  );
}
