import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/models/pokemon_detail.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/models/type_matchup.dart';
import 'package:flutter_app/screens/detail/battle_guide_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> relations({
  String? weak,
  String? resist,
  String? immune,
}) => {
  'damage_relations': {
    'double_damage_from': [
      if (weak != null) {'name': weak},
    ],
    'half_damage_from': [
      if (resist != null) {'name': resist},
    ],
    'no_damage_from': [
      if (immune != null) {'name': immune},
    ],
  },
};

const pikachu = PokemonDetail(
  id: 25,
  name: 'pikachu',
  heightDm: 4,
  weightHg: 60,
  types: ['electric'],
  stats: [PokemonStat(name: 'speed', value: 90)],
  abilities: [],
  imageUrl: '',
);

class GuideApi extends PokeApiService {
  int tries = 0;
  @override
  Future<List<PokemonSummary>> search(String query) async => [
    const PokemonSummary(id: 25, name: 'pikachu'),
    if (query == 'mud') const PokemonSummary(id: 258, name: 'mudkip'),
  ];

  @override
  Future<PokemonDetail> fetchDetail(int id) async {
    if (++tries == 1) throw const PokeApiException('Gagal');
    return const PokemonDetail(
      id: 258,
      name: 'mudkip',
      heightDm: 4,
      weightHg: 76,
      types: ['water'],
      stats: [PokemonStat(name: 'speed', value: 40)],
      abilities: [],
      imageUrl: '',
    );
  }

  @override
  Future<TypeMatchup> fetchMatchup(List<String> types) async =>
      TypeMatchup.fromTypes([
        relations(weak: types.first == 'electric' ? 'ground' : 'electric'),
      ]);
}

void main() {
  test(
    'dua tipe mengalikan efek, kekebalan menang, cache dipakai ulang',
    () async {
      var calls = 0;
      final api = PokeApiService(
        client: MockClient((req) async {
          calls++;
          final type = req.url.pathSegments.last;
          final response = type == 'fire'
              ? relations(weak: 'rock', resist: 'grass')
              : relations(weak: 'rock', resist: 'grass', immune: 'ground');
          return http.Response(jsonEncode(response), 200);
        }),
      );
      addTearDown(api.dispose);
      final chart = await api.fetchMatchup(['fire', 'flying']);
      expect(chart.against('rock'), 4);
      expect(chart.against('grass'), 0.25);
      expect(chart.against('ground'), 0);
      expect(chart.against('normal'), 1);
      await api.fetchMatchup(['fire']);
      expect(calls, 2);
      await expectLater(api.fetchMatchup([]), throwsA(isA<PokeApiException>()));
    },
  );

  testWidgets('cari lawan berbeda, coba lagi, bandingkan dan ganti lawan', (
    tester,
  ) async {
    final api = GuideApi();
    addTearDown(api.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: BattleGuideScreen(pokemon: pikachu, apiService: api),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Lemah 2×'), findsOneWidget);
    Future<void> search(String name) async {
      await tester.enterText(find.byType(TextField), name);
      await tester.pump(const Duration(milliseconds: 280));
      await tester.pumpAndSettle();
    }

    await search('pikachu');
    expect(find.textContaining('Lawan tidak ditemukan'), findsOneWidget);
    await search('mud');
    await tester.ensureVisible(find.text('Mudkip'));
    await tester.tap(find.text('Mudkip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pikachu → Mudkip'), findsOneWidget);
    expect(find.textContaining('Mudkip → Pikachu'), findsOneWidget);
    expect(find.byIcon(Icons.compare_arrows_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.catching_pokemon), findsNWidgets(2));
    expect(find.text('90'), findsWidgets);
    expect(find.text('40'), findsWidgets);
    await tester.tap(find.text('Ganti lawan'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.textContaining('Pikachu → Mudkip'), findsNothing);
  });
}
