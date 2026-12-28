import 'dart:convert';

import 'package:flutter_app/models/evolution_stage.dart';
import 'package:flutter_app/models/pokemon_detail.dart';
import 'package:flutter_app/models/pokemon_species.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_app/utils/id_from_url.dart';
import 'package:flutter_app/utils/pokemon_labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Potongan respons asli PokeAPI (Pikachu, rantai Pichu) untuk tes tanpa internet.
const _pokemon25 =
    r'''{"id": 25, "name": "pikachu", "height": 4, "weight": 60, "types": [{"slot": 1, "type": {"name": "electric", "url": "https://pokeapi.co/api/v2/type/13/"}}], "stats": [{"base_stat": 35, "effort": 0, "stat": {"name": "hp", "url": "https://pokeapi.co/api/v2/stat/1/"}}, {"base_stat": 55, "effort": 0, "stat": {"name": "attack", "url": "https://pokeapi.co/api/v2/stat/2/"}}, {"base_stat": 40, "effort": 0, "stat": {"name": "defense", "url": "https://pokeapi.co/api/v2/stat/3/"}}, {"base_stat": 50, "effort": 0, "stat": {"name": "special-attack", "url": "https://pokeapi.co/api/v2/stat/4/"}}, {"base_stat": 50, "effort": 0, "stat": {"name": "special-defense", "url": "https://pokeapi.co/api/v2/stat/5/"}}, {"base_stat": 90, "effort": 2, "stat": {"name": "speed", "url": "https://pokeapi.co/api/v2/stat/6/"}}], "abilities": [{"is_hidden": false, "slot": 1, "ability": {"name": "static", "url": "https://pokeapi.co/api/v2/ability/9/"}}, {"is_hidden": true, "slot": 3, "ability": {"name": "lightning-rod", "url": "https://pokeapi.co/api/v2/ability/31/"}}], "cries": {"latest": "https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/latest/25.ogg", "legacy": "https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/legacy/25.ogg"}, "sprites": {"other": {"official-artwork": {"front_default": "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/25.png"}}}}''';
const _species25 =
    r'''{"id": 25, "is_legendary": false, "is_mythical": false, "habitat": {"name": "forest", "url": "https://pokeapi.co/api/v2/pokemon-habitat/2/"}, "generation": {"name": "generation-i", "url": "https://pokeapi.co/api/v2/generation/1/"}, "evolution_chain": {"url": "https://pokeapi.co/api/v2/evolution-chain/10/"}, "flavor_text_entries": [{"flavor_text": "\u307b\u3063\u307a\u305f\u306e\u3000\u308a\u3087\u3046\u304c\u308f\u306b\u3061\u3044\u3055\u3044\u3000\u3067\u3093\u304d\u3076\u304f\u308d\u3092\u3000\u3082\u3064\u3002\u30d4\u30f3\u30c1\u306e\u3068\u304d\u306b\u3000\u307b\u3046\u3067\u3093\u3059\u308b\u3002", "language": {"name": "ja-hrkt", "url": "https://pokeapi.co/api/v2/language/1/"}, "version": {"name": "red", "url": "https://pokeapi.co/api/v2/version/1/"}}, {"flavor_text": "When several of\nthese POK\u00e9MON\ngather, their\felectricity could\nbuild and cause\nlightning storms.", "language": {"name": "en", "url": "https://pokeapi.co/api/v2/language/9/"}, "version": {"name": "red", "url": "https://pokeapi.co/api/v2/version/1/"}}], "genera": [{"genus": "Mouse Pok\u00e9mon", "language": {"name": "en", "url": "https://pokeapi.co/api/v2/language/9/"}}]}''';
const _evolution10 =
    r'''{"id": 10, "chain": {"species": {"name": "pichu", "url": "https://pokeapi.co/api/v2/pokemon-species/172/"}, "evolution_details": [], "evolves_to": [{"species": {"name": "pikachu", "url": "https://pokeapi.co/api/v2/pokemon-species/25/"}, "evolution_details": [{"min_level": null, "trigger": {"name": "level-up", "url": "https://pokeapi.co/api/v2/evolution-trigger/1/"}, "item": null}], "evolves_to": [{"species": {"name": "raichu", "url": "https://pokeapi.co/api/v2/pokemon-species/26/"}, "evolution_details": [{"min_level": null, "trigger": {"name": "use-item", "url": "https://pokeapi.co/api/v2/evolution-trigger/3/"}, "item": {"name": "thunder-stone", "url": "https://pokeapi.co/api/v2/item/83/"}}], "evolves_to": []}]}]}}''';
const _speciesList =
    r'''{"count": 1025, "results": [{"name": "bulbasaur", "url": "https://pokeapi.co/api/v2/pokemon-species/1/"}, {"name": "ivysaur", "url": "https://pokeapi.co/api/v2/pokemon-species/2/"}, {"name": "venusaur", "url": "https://pokeapi.co/api/v2/pokemon-species/3/"}]}''';

Map<String, dynamic> _json(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('utils', () {
    test('idFromUrl', () {
      expect(idFromUrl('https://pokeapi.co/api/v2/pokemon-species/25/'), 25);
      expect(idFromUrl('https://pokeapi.co/api/v2/type/13'), 13);
      expect(idFromUrl('tanpa-angka'), 0);
    });

    test('label Indonesia', () {
      expect(PokemonLabels.type('electric'), 'Listrik');
      expect(PokemonLabels.stat('special-attack'), 'Serangan Khusus');
      expect(PokemonLabels.formatName('mr-mime'), 'Mr Mime');
      expect(PokemonLabels.number(25), '#025');
    });
  });

  group('models', () {
    test('PokemonSummary dari item list', () {
      final p = PokemonSummary.fromJson(const {
        'name': 'pikachu',
        'url': 'https://pokeapi.co/api/v2/pokemon-species/25/',
      });
      expect(p.id, 25);
      expect(p.imageUrl, endsWith('/official-artwork/25.png'));
    });

    test('PokemonDetail', () {
      final d = PokemonDetail.fromJson(_json(_pokemon25));
      expect(d.name, 'pikachu');
      expect(d.types, ['electric']);
      expect(d.stats, hasLength(6));
      expect(d.heightM, 0.4);
      expect(d.weightKg, 6.0);
      expect(d.cryUrl, endsWith('.ogg'));
    });

    test('PokemonSpecies membersihkan teks deskripsi', () {
      final s = PokemonSpecies.fromJson(_json(_species25));
      expect(s.genus, 'Mouse Pokémon');
      expect(s.description, isNot(contains('\n')));
      expect(s.evolutionChainUrl, endsWith('/evolution-chain/10/'));
    });

    test('EvolutionStage meratakan rantai', () {
      final stages = EvolutionStage.fromChainJson(_json(_evolution10));
      expect(stages.map((e) => e.name), ['pichu', 'pikachu', 'raichu']);
      expect(stages.map((e) => e.stage), [0, 1, 2]);
    });
  });

  group('PokeApiService', () {
    test(
      'tipe kedua tidak mengganti tipe utama ketika urutan filter dibalik',
      () async {
        final api = PokeApiService(
          client: MockClient((request) async {
            if (request.url.path.contains('/type/')) {
              final first = request.url.path.endsWith('/fire');
              return http.Response(
                jsonEncode({
                  'pokemon': [
                    {
                      'slot': first ? 1 : 2,
                      'pokemon': {'name': 'charizard', 'url': '/pokemon/6/'},
                    },
                  ],
                }),
                200,
              );
            }
            return http.Response(
              jsonEncode({
                'count': 1,
                'results': [
                  {'name': 'charizard', 'url': '/pokemon-species/6/'},
                ],
              }),
              200,
            );
          }),
        );
        addTearDown(api.dispose);
        final flying = await api.fetchByType('flying');
        expect(flying.single.primaryType, isNull);
        expect(api.cachedPrimaryType(6), isNull);
        for (final order in [
          ['flying', 'fire'],
          ['fire', 'flying'],
        ]) {
          final both = await api.fetchByTypes(order);
          expect(both.single.primaryType, 'fire');
          expect(api.cachedPrimaryType(6), 'fire');
        }
      },
    );

    test(
      'permintaan bersamaan berbagi hasil, error bisa diulang, cache dibatasi',
      () async {
        final calls = <int, int>{};
        final api = PokeApiService(
          client: MockClient((request) async {
            final id = int.parse(request.url.pathSegments.last);
            calls[id] = (calls[id] ?? 0) + 1;
            if (id == 25 && calls[id] == 1) {
              return http.Response('offline', 503);
            }
            return http.Response(
              _pokemon25,
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        );
        addTearDown(api.dispose);
        await expectLater(
          api.fetchDetail(25),
          throwsA(isA<PokeApiException>()),
        );
        await Future.wait([api.fetchPrimaryType(25), api.fetchDetail(25)]);
        expect(calls[25], 2);
        for (var id = 30; id < 70; id++) {
          await api.fetchDetail(id);
        }
        await api.fetchDetail(25);
        expect(calls[25], 3);
        expect(await api.fetchPrimaryType(25), 'electric');
        expect(calls[25], 3);
      },
    );

    test('search memakai list spesies dan cache', () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        return http.Response.bytes(
          utf8.encode(_speciesList),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final api = PokeApiService(client: client);

      final hasil = await api.search('saur');
      expect(hasil.map((p) => p.name), ['bulbasaur', 'ivysaur', 'venusaur']);
      final byNumber = await api.search('#002');
      expect(byNumber.single.name, 'ivysaur');
      expect(calls, 2); // limit=1 lalu limit=count; pencarian kedua dari cache
    });

    test('404 menjadi pesan yang ramah', () async {
      final api = PokeApiService(
        client: MockClient((_) async => http.Response('Not Found', 404)),
      );
      expect(() => api.fetchDetail(99999), throwsA(isA<PokeApiException>()));
    });
  });
}
