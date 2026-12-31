import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/providers/team_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'collection_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  PokemonSummary sample(int id) => PokemonSummary(id: id, name: 'pokemon-$id');

  group('PokemonSummary local JSON', () {
    test('toLocalJson dan fromLocalJson mempertahankan id dan name', () {
      const pikachu = PokemonSummary(id: 25, name: 'pikachu');
      final restored = PokemonSummary.fromLocalJson(pikachu.toLocalJson());

      expect(restored, pikachu);
      expect(restored.imageUrl, endsWith('/official-artwork/25.png'));
    });
  });

  group('TeamProvider', () {
    test(
      'penyimpanan gagal dibaca: tim lama tidak melempar error saat startup',
      () async {
        final store = CollectionStore()..failReads = true;
        final provider = TeamProvider();
        await provider.loadTeam();
        expect(provider.isLoaded, isFalse);
        store.failReads = false;
        await provider.loadTeam();
        expect(provider.isLoaded, isTrue);
      },
    );

    test('memulihkan anggota valid ketika format tim lama berubah', () async {
      SharedPreferences.setMockInitialValues({
        'my_team': '[{"name":25},{"id":25,"name":"pokemon-25"},false]',
      });

      final provider = TeamProvider();
      await provider.loadTeam();

      expect(provider.isLoaded, isTrue);
      expect(provider.members, [sample(25)]);
    });

    test('mulai kosong saat belum ada data tersimpan', () async {
      final provider = TeamProvider();
      await provider.loadTeam();

      expect(provider.isLoaded, isTrue);
      expect(provider.isEmpty, isTrue);
      expect(provider.count, 0);
      expect(provider.isFull, isFalse);
    });

    test('menambah Pokémon dan menyimpannya secara persisten', () async {
      final provider = TeamProvider();
      await provider.loadTeam();

      final added = await provider.addPokemon(sample(25));
      expect(added, isTrue);
      expect(provider.count, 1);
      expect(provider.isInTeam(25), isTrue);

      // Simulasi aplikasi dibuka ulang dengan instance baru.
      final reloaded = TeamProvider();
      await reloaded.loadTeam();
      expect(reloaded.members, [sample(25)]);
    });

    test('mencegah Pokémon duplikat masuk ke tim', () async {
      final provider = TeamProvider();
      await provider.loadTeam();

      expect(await provider.addPokemon(sample(1)), isTrue);
      expect(await provider.addPokemon(sample(1)), isFalse);
      expect(provider.count, 1);
    });

    test('membatasi tim maksimal 6 Pokémon', () async {
      final provider = TeamProvider();
      await provider.loadTeam();

      for (var id = 1; id <= TeamProvider.maxTeamSize; id++) {
        expect(await provider.addPokemon(sample(id)), isTrue);
      }

      expect(provider.isFull, isTrue);
      expect(await provider.addPokemon(sample(7)), isFalse);
      expect(provider.count, TeamProvider.maxTeamSize);
      expect(provider.isInTeam(7), isFalse);
    });

    test('menghapus Pokémon dan memperbarui penyimpanan lokal', () async {
      final provider = TeamProvider();
      await provider.loadTeam();
      await provider.addPokemon(sample(4));
      await provider.addPokemon(sample(7));

      await provider.removePokemon(4);
      expect(provider.isInTeam(4), isFalse);
      expect(provider.count, 1);

      final reloaded = TeamProvider();
      await reloaded.loadTeam();
      expect(reloaded.members, [sample(7)]);
    });
  });
}
