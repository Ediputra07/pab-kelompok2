import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/app_language.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/widgets/pokemon_card.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('label kartu berubah bersama bahasa tanpa memuat data', (
    tester,
  ) async {
    Future<void> showCard(String code) => tester.pumpWidget(
      LanguageScope(
        code: code,
        onChange: (_) {},
        child: const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 236,
              child: PokemonCard(
                pokemon: PokemonSummary(
                  id: 6,
                  name: 'charizard',
                  primaryType: 'fire',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await showCard('id');
    expect(find.text('Api'), findsOneWidget);
    await showCard('en');
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Api'), findsNothing);
  });

  testWidgets('pilihan bahasa berlaku di tab lain dan disimpan', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final api = PokeApiService(
      client: MockClient(
        (_) async => http.Response('{"count":0,"results":[]}', 200),
      ),
    );
    addTearDown(api.dispose);
    await tester.pumpWidget(MyApp(apiService: api));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsOneWidget);
    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Collection'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    await tester.tap(find.text('Collection'));
    await tester.pumpAndSettle();
    expect(find.text('My Collection'), findsOneWidget);
    expect(find.text('Owned'), findsOneWidget);
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Start Quiz'), findsOneWidget);
    expect(find.text('Silhouette'), findsOneWidget);
    expect(find.text('Number'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    await tester.tap(find.text('Number'));
    await tester.pumpAndSettle();
    expect(find.text('Guess the Number'), findsOneWidget);
    await tester.tap(find.text('Silhouette'));
    await tester.pumpAndSettle();
    expect(find.text('Guess the Silhouette'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('mondex_language'), 'en');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MyApp(apiService: api));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();
    expect(find.text('Koleksi'), findsOneWidget);
    expect(prefs.getString('mondex_language'), 'id');
  });
}
