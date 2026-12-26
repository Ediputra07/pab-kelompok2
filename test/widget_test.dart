import 'dart:convert';

import 'package:flutter/gestures.dart';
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

void main() {
  testWidgets(
    'Navigasi 4 tab Figma (Home, Mondex, Collection, Quiz) dan push ke Detail',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      final client = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'count': 1,
              'results': [
                {
                  'name': 'bulbasaur',
                  'url': 'https://pokeapi.co/api/v2/pokemon-species/1/',
                },
              ],
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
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
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsOneWidget);
      expect(find.text('#001 Bulbasaur'), findsOneWidget);

      // Kembali dari Detail ke daftar Mondex.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsNothing);
      expect(find.byType(PokemonListScreen), findsOneWidget);

      await tester.longPress(find.text('Bulbasaur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Collection'));
      await tester.pumpAndSettle();
      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizScreen), findsOneWidget);
    },
  );
}
