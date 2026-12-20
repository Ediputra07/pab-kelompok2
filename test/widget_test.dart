import 'dart:convert';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/pokemon_list_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('MyApp menampilkan PokemonListScreen sebagai halaman utama', (
    WidgetTester tester,
  ) async {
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

    expect(find.byType(PokemonListScreen), findsOneWidget);
    expect(find.text('MonDex'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsOneWidget);
  });
}
