import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/screens/pokemon_list_screen.dart';
import 'package:flutter_app/services/poke_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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
  group('PokemonListScreen', () {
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
      await tester.tap(find.widgetWithText(ChoiceChip, 'Api'));
      await tester.pumpAndSettle();

      expect(find.text('Charmander'), findsOneWidget);
      expect(find.text('Squirtle'), findsNothing);
      expect(find.textContaining('Tipe: Api'), findsOneWidget);

      // Ganti tipe ke "Air" -> memanggil /type/water.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Air'));
      await tester.pumpAndSettle();

      expect(find.text('Squirtle'), findsOneWidget);
      expect(find.text('Charmander'), findsNothing);

      // Pilih "Semua" -> kembali ke daftar utama.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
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
      await tester.tap(find.widgetWithText(ChoiceChip, 'Api'));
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
      await tester.tap(find.widgetWithText(ChoiceChip, 'Api'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Air'));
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
      await tester.pump();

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
  });
}
