import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/models/pokemon_filter.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/providers/collection_provider.dart';
import 'package:flutter_app/screens/pokemon_list_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_app/widgets/pokemon_card.dart';
import 'package:flutter_app/widgets/pokemon_filter_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _speciesEntry(int id, String name) => {
  'name': name,
  'url': 'https://pokeapi.co/api/v2/pokemon-species/$id/',
};

List<Map<String, dynamic>> _generateSpecies(int start, int count) {
  return List.generate(count, (i) {
    final id = start + i;
    return _speciesEntry(id, 'pokemon-$id');
  });
}

http.Response _jsonResponse(Object data, {int status = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(data)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PokemonListScreen', () {
    testWidgets('pencarian memakai cache sampai pengguna menyegarkan hasil', (
      tester,
    ) async {
      var indexRequests = 0;
      final api = PokeApiService(
        client: MockClient((request) async {
          if (request.url.queryParameters.containsKey('offset')) {
            return _jsonResponse({
              'count': 151,
              'results': _generateSpecies(1, 20),
            });
          }
          if (request.url.queryParameters['limit'] == '1') {
            return _jsonResponse({'count': 151});
          }
          indexRequests++;
          return _jsonResponse({
            'results': [
              _speciesEntry(25, indexRequests == 1 ? 'pikachu' : 'pichu'),
            ],
          });
        }),
      );
      addTearDown(api.dispose);
      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();
      for (final text in ['pika', 'pi']) {
        await tester.enterText(find.byType(SearchBar), text);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
      }
      expect(indexRequests, 1);
      expect(find.text('Pikachu'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(indexRequests, 2);
      expect(find.text('Pichu'), findsOneWidget);
      expect(find.text('Pikachu'), findsNothing);
    });

    testWidgets(
      'penyegaran manual meminta halaman baru dan mempertahankan hasil saat gagal',
      (tester) async {
        var calls = 0;
        final api = PokeApiService(
          client: MockClient((request) async {
            calls++;
            if (calls == 3) return _jsonResponse({}, status: 503);
            return _jsonResponse({
              'count': 20,
              'results': _generateSpecies(calls, 20),
            });
          }),
        );
        addTearDown(api.dispose);
        await tester.pumpWidget(
          MaterialApp(home: PokemonListScreen(apiService: api)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pokemon 1'), findsOneWidget);

        for (final expected in [2, 3]) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, 400),
          );
          await tester.pumpAndSettle();
          expect(calls, expected);
          expect(find.text('Pokemon 1'), findsNothing);
          expect(find.text('Pokemon 2'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'penyegaran manual memuat ulang indeks dan filter tipe yang aktif',
      (tester) async {
        var pages = 0;
        var types = 0;
        final api = PokeApiService(
          client: MockClient((request) async {
            if (request.url.path.endsWith('/fire')) {
              types++;
              return _jsonResponse({
                'pokemon': [
                  {'pokemon': _speciesEntry(types, 'pokemon-$types')},
                ],
              });
            }
            pages++;
            return _jsonResponse({
              'count': 20,
              'results': _generateSpecies(1, 20),
            });
          }),
        );
        addTearDown(api.dispose);
        await tester.pumpWidget(
          MaterialApp(home: PokemonListScreen(apiService: api)),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Api'));
        await tester.pumpAndSettle();
        expect(types, 1);
        final before = pages;
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
        await tester.pumpAndSettle();
        expect(types, 2);
        expect(pages, greaterThan(before));
        expect(find.text('Pokemon 2'), findsOneWidget);
      },
    );

    testWidgets('dua tipe mengambil irisan dan Reset menghapus keduanya', (
      tester,
    ) async {
      final client = MockClient((request) async {
        final endpoint = request.url.pathSegments.last;
        if (endpoint == 'pokemon-species') {
          return _jsonResponse({
            'count': 151,
            'results': _generateSpecies(1, 20),
          });
        }
        final ids = endpoint == 'fire' ? [4, 5, 6] : [6, 12, 16];
        return _jsonResponse({
          'pokemon': [
            for (final id in ids) {'pokemon': _speciesEntry(id, 'pokemon-$id')},
          ],
        });
      });
      final api = PokeApiService(client: client);
      addTearDown(api.dispose);
      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Api'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      final panel = find.text('Kombinasi tipe');
      await tester.ensureVisible(panel);
      await tester.tap(panel);
      await tester.pumpAndSettle();
      final flying = find.widgetWithText(FilterChip, 'Terbang');
      await tester.ensureVisible(flying);
      await tester.pumpAndSettle();
      await tester.tap(flying);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Air'))
            .onSelected,
        isNull,
      );
      await tester.tap(find.text('Terapkan Filter'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Api + Terbang'), findsOneWidget);
      await tester.tap(find.text('Api').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Tipe: Terbang'), findsOneWidget);
      await tester.tap(find.text('Api').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Terbang + Api'), findsOneWidget);
      final cards = tester.widgetList<PokemonCard>(find.byType(PokemonCard));
      expect(cards.map((c) => c.pokemon.id), [6]);
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(PokemonFilterSheet),
          matching: find.text('Reset'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terapkan Filter'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Terbang + Api'), findsNothing);
      expect(
        tester
            .widgetList<PokemonCard>(find.byType(PokemonCard))
            .first
            .pokemon
            .id,
        1,
      );
    });

    testWidgets('menampilkan halaman awal dan infinite scroll tanpa duplikat', (
      tester,
    ) async {
      final pageRequests = <int>[];
      final client = MockClient((request) async {
        final offset =
            int.tryParse(request.url.queryParameters['offset'] ?? '0') ?? 0;
        final limit =
            int.tryParse(request.url.queryParameters['limit'] ?? '20') ?? 20;
        if (request.url.path.endsWith('/pokemon-species')) {
          pageRequests.add(offset);
          if (offset == 0) {
            return _jsonResponse({
              'count': 25,
              'results': _generateSpecies(1, limit),
            });
          }
          if (offset == 20) {
            // Halaman terakhir hanya 5 item (< 20) -> pagination berhenti.
            return _jsonResponse({
              'count': 25,
              'results': _generateSpecies(21, 5),
            });
          }
        }
        return _jsonResponse({'count': 25, 'results': const []});
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      expect(pageRequests, [0]);
      expect(find.text('Pokemon 1'), findsOneWidget);
      expect(find.text('#001'), findsOneWidget);

      // Scroll ke bawah untuk memicu halaman kedua (offset=20).
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -1800));
      await tester.pumpAndSettle();

      expect(pageRequests, [0, 20]);

      // Scroll sampai bagian paling bawah dan pastikan item #025 muncul serta
      // tidak ada request offset=25 karena halaman terakhir < 20 item.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -1800));
      await tester.pumpAndSettle();

      expect(find.text('Pokemon 25'), findsOneWidget);
      expect(find.text('Semua Pokémon sudah ditampilkan (25)'), findsOneWidget);
      expect(pageRequests, [0, 20]);
    });

    testWidgets('pencarian debounce untuk nama, nomor, dan hapus pencarian', (
      tester,
    ) async {
      final allSpecies = [
        ..._generateSpecies(1, 20),
        _speciesEntry(25, 'pikachu'),
        _speciesEntry(172, 'pichu'),
        _speciesEntry(731, 'pikipek'),
      ];

      var allSpeciesCalls = 0;
      final client = MockClient((request) async {
        final limit = request.url.queryParameters['limit'];
        final offset = request.url.queryParameters['offset'];
        if (offset == '0' && limit == '20') {
          return _jsonResponse({
            'count': allSpecies.length,
            'results': allSpecies.take(20).toList(),
          });
        }
        if (limit == '1') {
          return _jsonResponse({
            'count': allSpecies.length,
            'results': [allSpecies.first],
          });
        }
        allSpeciesCalls++;
        return _jsonResponse({
          'count': allSpecies.length,
          'results': allSpecies,
        });
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      // Ketik "pika": sebelum debounce (200ms) belum memanggil fetchAllSpecies.
      await tester.enterText(find.byType(SearchBar), 'pika');
      await tester.pump(const Duration(milliseconds: 200));
      expect(allSpeciesCalls, 0);

      // Setelah debounce 450ms selesai -> Pikachu (#025) muncul.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(allSpeciesCalls, 1);
      expect(find.text('Pikachu'), findsOneWidget);
      expect(find.text('#025'), findsOneWidget);
      expect(find.text('Pokemon 1'), findsNothing);

      // Cari berdasarkan nomor "#025".
      await tester.enterText(find.byType(SearchBar), '#025');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Pikachu'), findsOneWidget);

      // Cari berdasarkan nomor "25".
      await tester.enterText(find.byType(SearchBar), '25');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Pikachu'), findsOneWidget);

      // Hapus pencarian -> daftar utama kembali.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Pokemon 1'), findsOneWidget);
    });

    testWidgets('filter tipe Api, ganti ke Air, dan kembali ke Semua', (
      tester,
    ) async {
      final allSpecies = [
        _speciesEntry(1, 'bulbasaur'),
        _speciesEntry(4, 'charmander'),
        _speciesEntry(7, 'squirtle'),
      ];

      final client = MockClient((request) async {
        if (request.url.path == '/api/v2/type/fire') {
          return _jsonResponse({
            'pokemon': [
              {'pokemon': _speciesEntry(4, 'charmander')},
              // Varian Mega (> maxId) harus otomatis terfilter keluar.
              {
                'pokemon': {
                  'name': 'charizard-mega-x',
                  'url': 'https://pokeapi.co/api/v2/pokemon/10034/',
                },
              },
            ],
          });
        }
        if (request.url.path == '/api/v2/type/water') {
          return _jsonResponse({
            'pokemon': [
              {'pokemon': _speciesEntry(7, 'squirtle')},
            ],
          });
        }
        if (request.url.queryParameters['limit'] == '1') {
          return _jsonResponse({
            'count': allSpecies.length,
            'results': [allSpecies.first],
          });
        }
        return _jsonResponse({
          'count': allSpecies.length,
          'results': allSpecies,
        });
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bulbasaur'), findsOneWidget);

      // Pilih tipe "Api" -> memanggil /type/fire.
      await tester.tap(find.text('Api'));
      await tester.pumpAndSettle();

      expect(find.text('Charmander'), findsOneWidget);
      expect(find.text('Squirtle'), findsNothing);
      expect(find.textContaining('Tipe: Api'), findsOneWidget);

      // Lepas Api, lalu pilih Air.
      await tester.tap(find.text('Api').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Air'));
      await tester.pumpAndSettle();

      expect(find.text('Squirtle'), findsOneWidget);
      expect(find.text('Charmander'), findsNothing);

      // Pilih "Semua" -> kembali ke daftar utama.
      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();

      expect(find.text('Bulbasaur'), findsOneWidget);
    });

    testWidgets('menangani error awal, retry, dan empty state', (tester) async {
      var failFirstCall = true;
      final client = MockClient((request) async {
        if (failFirstCall) {
          return http.Response('Server Error', 500);
        }
        return _jsonResponse({
          'count': 1,
          'results': [_speciesEntry(1, 'bulbasaur')],
        });
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      // Error state muncul dengan tombol Coba Lagi.
      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      expect(find.text('Server error (500). Coba lagi.'), findsOneWidget);

      // Tekan Coba Lagi -> berhasil memuat data.
      failFirstCall = false;
      await tester.tap(find.widgetWithText(FilledButton, 'Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Bulbasaur'), findsOneWidget);

      // Pencarian tanpa hasil -> empty state muncul.
      await tester.enterText(find.byType(SearchBar), 'zzzzzz');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Pokémon tidak ditemukan'), findsOneWidget);
      expect(find.text('Reset Pencarian & Filter'), findsOneWidget);
    });

    testWidgets('error saat pagination menampilkan tombol Coba Lagi di bawah', (
      tester,
    ) async {
      var failPageTwo = true;
      final client = MockClient((request) async {
        final offset =
            int.tryParse(request.url.queryParameters['offset'] ?? '0') ?? 0;
        if (offset == 0) {
          return _jsonResponse({
            'count': 25,
            'results': _generateSpecies(1, 20),
          });
        }
        if (failPageTwo) {
          return http.Response('Server Error', 500);
        }
        return _jsonResponse({'count': 25, 'results': _generateSpecies(21, 5)});
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      // Scroll ke bawah untuk memicu halaman kedua yang gagal.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2500));
      await tester.pumpAndSettle();

      expect(find.text('Server error (500). Coba lagi.'), findsOneWidget);
      final retryButton = find.widgetWithText(OutlinedButton, 'Coba Lagi');
      expect(retryButton, findsOneWidget);

      // Pastikan tombol terlihat di viewport sebelum ditekan.
      await tester.ensureVisible(retryButton);
      await tester.pumpAndSettle();

      // Tekan Coba Lagi -> halaman kedua berhasil dimuat.
      failPageTwo = false;
      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -1000));
      await tester.pumpAndSettle();
      expect(find.text('Pokemon 25'), findsOneWidget);
    });

    testWidgets('integrasi search dan filter tipe tidak saling bertabrakan', (
      tester,
    ) async {
      final allSpecies = [
        _speciesEntry(4, 'charmander'),
        _speciesEntry(5, 'charmeleon'),
        _speciesEntry(37, 'vulpix'),
        _speciesEntry(7, 'squirtle'),
      ];

      final client = MockClient((request) async {
        if (request.url.path == '/api/v2/type/fire') {
          return _jsonResponse({
            'pokemon': [
              {'pokemon': _speciesEntry(4, 'charmander')},
              {'pokemon': _speciesEntry(5, 'charmeleon')},
              {'pokemon': _speciesEntry(37, 'vulpix')},
            ],
          });
        }
        if (request.url.queryParameters['limit'] == '1') {
          return _jsonResponse({
            'count': allSpecies.length,
            'results': [allSpecies.first],
          });
        }
        return _jsonResponse({
          'count': allSpecies.length,
          'results': allSpecies,
        });
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      // Pilih tipe Api -> Charmander, Charmeleon, Vulpix muncul.
      await tester.tap(find.text('Api'));
      await tester.pumpAndSettle();
      expect(find.text('Vulpix'), findsOneWidget);
      expect(find.text('Charmander'), findsOneWidget);

      // Tambah kata kunci "char" -> hanya Charmander & Charmeleon yang tersisa.
      await tester.enterText(find.byType(SearchBar), 'char');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Charmander'), findsOneWidget);
      expect(find.text('Charmeleon'), findsOneWidget);
      expect(find.text('Vulpix'), findsNothing);

      // Tanda nomor tanpa angka harus memberi hasil kosong, juga saat difilter.
      await tester.enterText(find.byType(SearchBar), '#');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonCard), findsNothing);

      await tester.enterText(find.byType(SearchBar), '#004');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Charmander'), findsOneWidget);
      expect(find.text('Charmeleon'), findsNothing);
    });

    testWidgets('request lama yang lambat tidak menimpa hasil filter terbaru', (
      tester,
    ) async {
      final fireCompleter = Completer<http.Response>();
      final allSpecies = [
        _speciesEntry(4, 'charmander'),
        _speciesEntry(7, 'squirtle'),
      ];

      final client = MockClient((request) async {
        if (request.url.path == '/api/v2/type/fire') {
          return fireCompleter.future;
        }
        if (request.url.path == '/api/v2/type/water') {
          return _jsonResponse({
            'pokemon': [
              {'pokemon': _speciesEntry(7, 'squirtle')},
            ],
          });
        }
        if (request.url.queryParameters['limit'] == '1') {
          return _jsonResponse({
            'count': allSpecies.length,
            'results': [allSpecies.first],
          });
        }
        return _jsonResponse({
          'count': allSpecies.length,
          'results': allSpecies,
        });
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      // Pilih Api (ditahan lambat), lalu langsung pindah ke Air.
      await tester.tap(find.text('Api'));
      await tester.pump();
      await tester.tap(find.text('Api').first);
      await tester.pump();
      await tester.tap(find.text('Air'));
      await tester.pumpAndSettle();

      expect(find.text('Squirtle'), findsOneWidget);

      // Saat response Api baru datang belakangan, Squirtle tetap tampil.
      fireCompleter.complete(
        _jsonResponse({
          'pokemon': [
            {'pokemon': _speciesEntry(4, 'charmander')},
          ],
        }),
      );
      await tester.pumpAndSettle();

      expect(find.text('Squirtle'), findsOneWidget);
      expect(find.text('Charmander'), findsNothing);
    });

    testWidgets('callback onPokemonTap mengirim PokemonSummary yang diklik', (
      tester,
    ) async {
      PokemonSummary? tapped;
      final client = MockClient((request) async {
        return _jsonResponse({
          'count': 1,
          'results': [_speciesEntry(25, 'pikachu')],
        });
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: PokemonListScreen(
            apiService: api,
            onPokemonTap: (pokemon) => tapped = pokemon,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pikachu'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();

      expect(tapped, const PokemonSummary(id: 25, name: 'pikachu'));
    });

    testWidgets('mencegah request pagination ganda saat masih loading', (
      tester,
    ) async {
      final pageTwoCompleter = Completer<http.Response>();
      var pageTwoCalls = 0;

      final client = MockClient((request) async {
        final offset =
            int.tryParse(request.url.queryParameters['offset'] ?? '0') ?? 0;
        if (offset == 0) {
          return _jsonResponse({
            'count': 40,
            'results': _generateSpecies(1, 20),
          });
        }
        pageTwoCalls++;
        return pageTwoCompleter.future;
      });

      final api = PokeApiService(client: client);
      addTearDown(api.dispose);

      await tester.pumpWidget(
        MaterialApp(home: PokemonListScreen(apiService: api)),
      );
      await tester.pumpAndSettle();

      // Drag ke bawah berkali-kali saat halaman 2 masih tertahan.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2500));
      await tester.pump();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();

      expect(pageTwoCalls, 1);

      // Selesaikan halaman 2.
      pageTwoCompleter.complete(
        _jsonResponse({'count': 40, 'results': _generateSpecies(21, 5)}),
      );
      await tester.pumpAndSettle();
      expect(pageTwoCalls, 1);
    });

    testWidgets(
      'filter setiap generasi Gen I sampai Gen IX sesuai rentang ID',
      (tester) async {
        final allSpecies = [
          _speciesEntry(1, 'bulbasaur'),
          _speciesEntry(151, 'mew'),
          _speciesEntry(152, 'chikorita'),
          _speciesEntry(251, 'celebi'),
          _speciesEntry(252, 'treecko'),
          _speciesEntry(386, 'deoxys'),
          _speciesEntry(387, 'turtwig'),
          _speciesEntry(493, 'arceus'),
          _speciesEntry(494, 'victini'),
          _speciesEntry(649, 'genesect'),
          _speciesEntry(650, 'chespin'),
          _speciesEntry(721, 'volcanion'),
          _speciesEntry(722, 'rowlet'),
          _speciesEntry(809, 'melmetal'),
          _speciesEntry(810, 'grookey'),
          _speciesEntry(905, 'enamorus'),
          _speciesEntry(906, 'sprigatito'),
          _speciesEntry(1025, 'pecharunt'),
        ];

        final client = MockClient((request) async {
          final limit = request.url.queryParameters['limit'];
          final offset = request.url.queryParameters['offset'];
          if (offset == '0' && limit == '20') {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': allSpecies,
            });
          }
          if (limit == '1') {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': [allSpecies.first],
            });
          }
          return _jsonResponse({
            'count': allSpecies.length,
            'results': allSpecies,
          });
        });

        final api = PokeApiService(client: client);
        addTearDown(api.dispose);

        await tester.pumpWidget(
          MaterialApp(home: PokemonListScreen(apiService: api)),
        );
        await tester.pumpAndSettle();

        final expectedByGen = <PokemonGeneration, List<String>>{
          PokemonGeneration.gen1: ['Bulbasaur', 'Mew'],
          PokemonGeneration.gen2: ['Chikorita', 'Celebi'],
          PokemonGeneration.gen3: ['Treecko', 'Deoxys'],
          PokemonGeneration.gen4: ['Turtwig', 'Arceus'],
          PokemonGeneration.gen5: ['Victini', 'Genesect'],
          PokemonGeneration.gen6: ['Chespin', 'Volcanion'],
          PokemonGeneration.gen7: ['Rowlet', 'Melmetal'],
          PokemonGeneration.gen8: ['Grookey', 'Enamorus'],
          PokemonGeneration.gen9: ['Sprigatito', 'Pecharunt'],
        };

        for (final entry in expectedByGen.entries) {
          await tester.tap(find.byIcon(Icons.tune));
          await tester.pumpAndSettle();

          final genFinder = find.text(entry.key.label);
          await tester.ensureVisible(genFinder);
          await tester.tap(genFinder);
          await tester.pumpAndSettle();

          await tester.tap(find.text('Terapkan Filter'));
          await tester.pumpAndSettle();

          final cards = tester.widgetList<PokemonCard>(
            find.byType(PokemonCard),
          );
          expect(cards, hasLength(2));
          for (final name in entry.value) {
            expect(find.text(name), findsOneWidget);
          }
        }
      },
    );

    testWidgets(
      'pengurutan Nomor Naik, Nomor Turun, dan Nama A-Z konsisten di seluruh hasil',
      (tester) async {
        // Simulasi 25 spesies: halaman awal hanya #001..#020, sedangkan
        // #021..#025 (termasuk #025 Abra dan #1025 Pecharunt) ada di daftar penuh.
        final allSpecies = [
          ..._generateSpecies(1, 20),
          _speciesEntry(25, 'abra'),
          _speciesEntry(500, 'zubat'),
          _speciesEntry(1025, 'pecharunt'),
        ];

        final client = MockClient((request) async {
          final limit = request.url.queryParameters['limit'];
          final offset = request.url.queryParameters['offset'];
          if (offset == '0' && limit == '20') {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': allSpecies.take(20).toList(),
            });
          }
          if (limit == '1') {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': [allSpecies.first],
            });
          }
          return _jsonResponse({
            'count': allSpecies.length,
            'results': allSpecies,
          });
        });

        final api = PokeApiService(client: client);
        addTearDown(api.dispose);

        await tester.pumpWidget(
          MaterialApp(home: PokemonListScreen(apiService: api)),
        );
        await tester.pumpAndSettle();

        // Awalnya Nomor Naik: #001 pertama.
        expect(
          tester
              .widgetList<PokemonCard>(find.byType(PokemonCard))
              .first
              .pokemon
              .id,
          1,
        );

        // Ubah ke Nomor Menurun (#1025 – #0001).
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        final descFinder = find.text(PokemonSortOption.numberDesc.label);
        await tester.ensureVisible(descFinder);
        await tester.tap(descFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        // Harus dimulai dari #1025 (bukan #020 dari halaman pertama saja).
        final descCards = tester
            .widgetList<PokemonCard>(find.byType(PokemonCard))
            .toList();
        expect(descCards.first.pokemon.id, 1025);
        expect(descCards[1].pokemon.id, 500);

        // Scroll ke bawah untuk memastikan pagination memunculkan #001 di akhir.
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -2400),
        );
        await tester.pumpAndSettle();
        expect(find.text('#001'), findsOneWidget);

        // Ubah ke Nama A–Z -> Abra (#025) muncul paling awal.
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        final nameFinder = find.text(PokemonSortOption.nameAsc.label);
        await tester.ensureVisible(nameFinder);
        await tester.tap(nameFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        final alphaCards = tester
            .widgetList<PokemonCard>(find.byType(PokemonCard))
            .toList();
        expect(alphaCards.first.pokemon.name, 'abra');

        // Kembali ke Nomor Menaik -> #001 kembali pertama.
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        final ascFinder = find.text(PokemonSortOption.numberAsc.label);
        await tester.ensureVisible(ascFinder);
        await tester.tap(ascFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        expect(
          tester
              .widgetList<PokemonCard>(find.byType(PokemonCard))
              .first
              .pokemon
              .id,
          1,
        );
      },
    );

    testWidgets(
      'kombinasi filter generasi + pencarian, serta Reset dan Terapkan',
      (tester) async {
        final allSpecies = [
          _speciesEntry(4, 'charmander'),
          _speciesEntry(6, 'charizard'),
          _speciesEntry(155, 'cyndaquil'),
          _speciesEntry(813, 'scorbunny'),
        ];

        final client = MockClient((request) async {
          final limit = request.url.queryParameters['limit'];
          final offset = request.url.queryParameters['offset'];
          if (offset == '0' && limit == '20') {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': allSpecies,
            });
          }
          if (limit == '1') {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': [allSpecies.first],
            });
          }
          return _jsonResponse({
            'count': allSpecies.length,
            'results': allSpecies,
          });
        });

        final api = PokeApiService(client: client);
        addTearDown(api.dispose);

        await tester.pumpWidget(
          MaterialApp(home: PokemonListScreen(apiService: api)),
        );
        await tester.pumpAndSettle();

        // Buka bottom sheet, pilih Gen I · Kanto dan Nama A–Z, lalu Terapkan.
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        await tester.tap(find.text(PokemonGeneration.gen1.label));
        await tester.pumpAndSettle();
        final nameFinder = find.text(PokemonSortOption.nameAsc.label);
        await tester.ensureVisible(nameFinder);
        await tester.tap(nameFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        expect(find.text('Charizard'), findsOneWidget);
        expect(find.text('Charmander'), findsOneWidget);
        expect(find.text('Cyndaquil'), findsNothing);

        // Gabungkan dengan pencarian "mander" -> hanya Charmander yang tersisa.
        await tester.enterText(find.byType(SearchBar), 'mander');
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        expect(find.text('Charmander'), findsOneWidget);
        expect(find.text('Charizard'), findsNothing);

        // Hapus pencarian, lalu buka bottom sheet -> tekan Reset -> Terapkan.
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();

        // Pastikan RadioGroup hanya memiliki satu nilai aktif.
        final radioGroup = tester.widget<RadioGroup<PokemonSortOption>>(
          find.byType(RadioGroup<PokemonSortOption>),
        );
        expect(radioGroup.groupValue, PokemonSortOption.nameAsc);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Reset'));
        await tester.pumpAndSettle();

        final resetRadioGroup = tester.widget<RadioGroup<PokemonSortOption>>(
          find.byType(RadioGroup<PokemonSortOption>),
        );
        expect(resetRadioGroup.groupValue, PokemonSortOption.numberAsc);

        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        // Seluruh daftar kembali (Cyndaquil & Scorbunny muncul lagi).
        expect(find.text('Cyndaquil'), findsOneWidget);
        expect(find.text('Scorbunny'), findsOneWidget);
      },
    );

    testWidgets(
      'gestur F9: double tap toggleFavorite, long press toggleOwned, SnackBar, dan status tidak tertukar',
      (tester) async {
        final allSpecies = [
          _speciesEntry(1, 'bulbasaur'),
          _speciesEntry(4, 'charmander'),
          ..._generateSpecies(5, 21),
        ];

        final client = MockClient((request) async {
          final offset =
              int.tryParse(request.url.queryParameters['offset'] ?? '0') ?? 0;
          final limit =
              int.tryParse(request.url.queryParameters['limit'] ?? '20') ?? 20;
          if (offset == 0 && limit == 20) {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': allSpecies.take(20).toList(),
            });
          }
          if (limit == 1) {
            return _jsonResponse({
              'count': allSpecies.length,
              'results': [allSpecies.first],
            });
          }
          return _jsonResponse({
            'count': allSpecies.length,
            'results': allSpecies,
          });
        });

        final api = PokeApiService(client: client);
        final collection = CollectionProvider();
        await collection.loadCollection();
        addTearDown(api.dispose);
        addTearDown(collection.dispose);

        PokemonSummary? tapped;
        await tester.pumpWidget(
          MaterialApp(
            home: PokemonListScreen(
              apiService: api,
              collectionProvider: collection,
              onPokemonTap: (pokemon) => tapped = pokemon,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bulbasaurCard = find.widgetWithText(PokemonCard, 'Bulbasaur');
        final charmanderCard = find.widgetWithText(PokemonCard, 'Charmander');

        // Awalnya Bulbasaur belum favorit.
        expect(
          find.descendant(
            of: bulbasaurCard,
            matching: find.byIcon(Icons.favorite_border),
          ),
          findsOneWidget,
        );

        // Double tap pada Bulbasaur -> toggleFavorite + ikon hati merah + SnackBar.
        await tester.tap(bulbasaurCard);
        await tester.pump(kDoubleTapMinTime);
        await tester.tap(bulbasaurCard);
        await tester.pumpAndSettle();

        expect(collection.isFavorite(1), isTrue);
        expect(collection.isFavorite(4), isFalse);
        expect(
          find.descendant(
            of: bulbasaurCard,
            matching: find.byIcon(Icons.favorite),
          ),
          findsOneWidget,
        );
        expect(find.text('Bulbasaur ditambahkan ke Favorit.'), findsOneWidget);

        // Long press pada Charmander -> toggleOwned + ikon check_circle + SnackBar.
        await tester.longPress(charmanderCard);
        await tester.pumpAndSettle();

        expect(collection.isOwned(4), isTrue);
        expect(collection.isOwned(1), isFalse);
        expect(
          find.descendant(
            of: charmanderCard,
            matching: find.byIcon(Icons.check_circle),
          ),
          findsOneWidget,
        );
        expect(find.text('Charmander ditambahkan ke Koleksi.'), findsOneWidget);

        // Single tap tetap memanggil onTap untuk membuka Detail.
        await tester.tap(bulbasaurCard);
        await tester.pump(kDoubleTapTimeout);
        await tester.pumpAndSettle();
        expect(tapped, const PokemonSummary(id: 1, name: 'bulbasaur'));

        // Ubah urutan ke Nomor Menurun -> scroll ke bawah -> status kartu tidak tertukar.
        await tester.tap(find.byIcon(Icons.tune));
        await tester.pumpAndSettle();
        final descFinder = find.text(PokemonSortOption.numberDesc.label);
        await tester.ensureVisible(descFinder);
        await tester.pumpAndSettle();
        await tester.tap(descFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();

        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -2400),
        );
        await tester.pumpAndSettle();

        final bulbasaurAfterSort = find.widgetWithText(
          PokemonCard,
          'Bulbasaur',
        );
        final charmanderAfterSort = find.widgetWithText(
          PokemonCard,
          'Charmander',
        );
        await tester.ensureVisible(bulbasaurAfterSort);
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: bulbasaurAfterSort,
            matching: find.byIcon(Icons.favorite),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: charmanderAfterSort,
            matching: find.byIcon(Icons.check_circle),
          ),
          findsOneWidget,
        );

        // Double tap ulang Bulbasaur -> hapus dari Favorit + SnackBar.
        await tester.tap(bulbasaurAfterSort);
        await tester.pump(kDoubleTapMinTime);
        await tester.tap(bulbasaurAfterSort);
        await tester.pumpAndSettle();

        expect(collection.isFavorite(1), isFalse);
        expect(
          find.descendant(
            of: bulbasaurAfterSort,
            matching: find.byIcon(Icons.favorite_border),
          ),
          findsOneWidget,
        );
        expect(find.text('Bulbasaur dihapus dari Favorit.'), findsOneWidget);

        // Long press ulang Charmander -> hapus dari Koleksi + SnackBar.
        await tester.ensureVisible(charmanderAfterSort);
        await tester.pumpAndSettle();
        await tester.longPress(charmanderAfterSort);
        await tester.pumpAndSettle();

        expect(collection.isOwned(4), isFalse);
        expect(find.text('Charmander dihapus dari Koleksi.'), findsOneWidget);
      },
    );
  });
}
