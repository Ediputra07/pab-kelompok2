import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/providers/collection_provider.dart';
import 'package:flutter_app/screens/detail/pokemon_detail_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_app/services/bgm_service.dart';
import 'package:flutter_app/widgets/stat_bar.dart';
import 'package:flutter_app/widgets/type_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _jsonResponse(Object body, {int statusCode = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

Map<String, dynamic> _pikachuDetailJson({bool withCry = true}) => {
  'id': 25,
  'name': 'pikachu',
  'height': 4,
  'weight': 60,
  'types': [
    {
      'slot': 1,
      'type': {'name': 'electric'},
    },
  ],
  'stats': [
    {
      'base_stat': 35,
      'stat': {'name': 'hp'},
    },
    {
      'base_stat': 55,
      'stat': {'name': 'attack'},
    },
    {
      'base_stat': 40,
      'stat': {'name': 'defense'},
    },
    {
      'base_stat': 50,
      'stat': {'name': 'special-attack'},
    },
    {
      'base_stat': 50,
      'stat': {'name': 'special-defense'},
    },
    {
      'base_stat': 90,
      'stat': {'name': 'speed'},
    },
  ],
  'abilities': [
    {
      'is_hidden': false,
      'ability': {'name': 'static'},
    },
  ],
  'sprites': {
    'other': {
      'official-artwork': {'front_default': 'https://example.com/25.png'},
    },
  },
  'cries': withCry
      ? {'latest': 'https://example.com/pikachu.ogg', 'legacy': null}
      : {'latest': null, 'legacy': null},
};

Map<String, dynamic> _pikachuSpeciesJson() => {
  'id': 25,
  'flavor_text_entries': [
    {
      'flavor_text':
          'When several of these POKéMON\ngather, lightning strikes.',
      'language': {'name': 'en'},
    },
  ],
  'genera': [
    {
      'genus': 'Mouse Pokémon',
      'language': {'name': 'en'},
    },
  ],
  'evolution_chain': {'url': 'https://pokeapi.co/api/v2/evolution-chain/10/'},
  'is_legendary': false,
  'is_mythical': false,
  'habitat': {'name': 'forest'},
  'generation': {'name': 'generation-i'},
};

Map<String, dynamic> _evolutionChainJson() => {
  'chain': {
    'species': {
      'name': 'pichu',
      'url': 'https://pokeapi.co/api/v2/pokemon-species/172/',
    },
    'evolution_details': [],
    'evolves_to': [
      {
        'species': {
          'name': 'pikachu',
          'url': 'https://pokeapi.co/api/v2/pokemon-species/25/',
        },
        'evolution_details': [
          {
            'min_level': null,
            'trigger': {'name': 'level-up'},
            'item': null,
          },
        ],
        'evolves_to': [
          {
            'species': {
              'name': 'raichu',
              'url': 'https://pokeapi.co/api/v2/pokemon-species/26/',
            },
            'evolution_details': [
              {
                'min_level': null,
                'trigger': {'name': 'use-item'},
                'item': {'name': 'thunder-stone'},
              },
            ],
            'evolves_to': [],
          },
        ],
      },
    ],
  },
};

class _TestMusic implements BgmService {
  final changes = <bool>[];
  @override
  Future<void> beginCry() async => changes.add(true);
  @override
  Future<void> endCry() async => changes.add(false);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'PokemonDetailScreen menampilkan Info, Stats, Evolusi, dan suara',
    (WidgetTester tester) async {
      String? playedCryUrl;
      final music = _TestMusic();

      final client = MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/v2/pokemon/25') {
          return _jsonResponse(_pikachuDetailJson());
        }
        if (path == '/api/v2/pokemon-species/25') {
          return _jsonResponse(_pikachuSpeciesJson());
        }
        if (path == '/api/v2/evolution-chain/10') {
          return _jsonResponse(_evolutionChainJson());
        }
        if (path == '/api/v2/pokemon/26') {
          return _jsonResponse({
            ..._pikachuDetailJson(withCry: false),
            'id': 26,
            'name': 'raichu',
          });
        }
        if (path == '/api/v2/pokemon-species/26') {
          return _jsonResponse({..._pikachuSpeciesJson(), 'id': 26});
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final api = PokeApiService(client: client);
      final collectionProvider = CollectionProvider();
      await collectionProvider.loadCollection();
      addTearDown(api.dispose);
      addTearDown(collectionProvider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<CollectionProvider>.value(
          value: collectionProvider,
          child: Provider<BgmService>.value(
            value: music,
            child: MaterialApp(
              home: PokemonDetailScreen(
                pokemon: const PokemonSummary(id: 25, name: 'pikachu'),
                apiService: api,
                onPlayCry: (url) async {
                  expect(music.changes, [true]);
                  playedCryUrl = url;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header & semua bagian tampil seperti desain Figma (Info, Stats, Evolusi).
      expect(find.text('#025'), findsOneWidget);
      expect(find.text('Pikachu'), findsWidgets);
      expect(find.text('Listrik'), findsOneWidget);
      expect(find.text('Tentang Pokémon'), findsOneWidget);
      expect(find.text('0.4 m'), findsOneWidget);
      expect(find.text('6.0 kg'), findsOneWidget);
      expect(find.text('Static'), findsOneWidget);
      expect(find.text('Statistik Dasar'), findsOneWidget);
      expect(find.text('Total: 320'), findsOneWidget);
      expect(find.byType(TypeChip), findsOneWidget);
      expect(find.byType(StatBar), findsNWidgets(6));
      final speedBar = find.descendant(
        of: find.widgetWithText(StatBar, 'Kecepatan'),
        matching: find.byType(LinearProgressIndicator),
      );
      expect(tester.widget<LinearProgressIndicator>(speedBar).value, 90 / 255);
      expect(find.text('Kecepatan'), findsOneWidget);
      expect(find.text('Pichu'), findsOneWidget);
      expect(find.text('Raichu'), findsOneWidget);
      expect(find.text('Thunder Stone'), findsOneWidget);
      expect(find.text('Data dari PokeAPI'), findsOneWidget);

      // Putar suara.
      await tester.tap(find.text('Putar Suara'));
      await tester.pumpAndSettle();
      expect(music.changes, [true, false]);
      expect(playedCryUrl, 'https://example.com/pikachu.ogg');

      // Tambah & hapus favorit lewat tombol hati (muncul floating top toast).
      await tester.tap(find.byTooltip('Tambahkan ke favorit'));
      await tester.pumpAndSettle();
      expect(collectionProvider.isFavorite(25), isTrue);
      expect(collectionProvider.isOwned(25), isFalse);
      expect(find.text('Ditambahkan ke Favorit'), findsOneWidget);
      expect(find.text('Pikachu (#025) · 1 favorit'), findsOneWidget);

      await tester.tap(find.byTooltip('Tutup notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Ditambahkan ke Favorit'), findsNothing);

      // Tambah koleksi (dimiliki) lewat tombol bawah.
      await tester.tap(find.text('Tambahkan ke Koleksi'));
      await tester.pumpAndSettle();
      expect(collectionProvider.isOwned(25), isTrue);
      expect(find.text('Ditambahkan ke Koleksi'), findsOneWidget);
      expect(find.text('Pikachu (#025) · 1 dimiliki'), findsOneWidget);
      expect(find.text('Hapus dari Koleksi'), findsOneWidget);

      await tester.tap(find.byTooltip('Tutup notifikasi'));
      await tester.pumpAndSettle();

      // Ketuk Raichu di kartu Evolusi untuk membuka detailnya.
      expect(find.text('Evolusi'), findsOneWidget);
      await tester.ensureVisible(find.text('Raichu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Raichu'));
      await tester.pumpAndSettle();
      expect(find.text('#026'), findsOneWidget);
      expect(find.text('Raichu'), findsWidgets);
      expect(find.text('Putar Suara'), findsNothing);
    },
  );

  testWidgets('PokemonDetailScreen menampilkan error dan tombol Coba Lagi', (
    WidgetTester tester,
  ) async {
    var failFirst = true;

    final client = MockClient((request) async {
      if (failFirst) {
        return _jsonResponse({}, statusCode: 500);
      }
      final path = request.url.path;
      if (path == '/api/v2/pokemon/25') {
        return _jsonResponse(_pikachuDetailJson(withCry: false));
      }
      if (path == '/api/v2/pokemon-species/25') {
        return _jsonResponse(_pikachuSpeciesJson());
      }
      if (path == '/api/v2/evolution-chain/10') {
        return _jsonResponse(_evolutionChainJson());
      }
      return _jsonResponse({}, statusCode: 404);
    });

    final api = PokeApiService(client: client);
    final collectionProvider = CollectionProvider();
    await collectionProvider.loadCollection();
    addTearDown(api.dispose);
    addTearDown(collectionProvider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionProvider>.value(
        value: collectionProvider,
        child: MaterialApp(
          home: PokemonDetailScreen(
            pokemon: const PokemonSummary(id: 25, name: 'pikachu'),
            apiService: api,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coba Lagi'), findsOneWidget);

    failFirst = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Tentang Pokémon'), findsOneWidget);
    expect(find.text('Pikachu'), findsWidgets);
  });
}
