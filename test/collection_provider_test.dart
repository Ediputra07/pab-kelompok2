import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/providers/collection_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  PokemonSummary sample(int id) => PokemonSummary(id: id, name: 'pokemon-$id');

  group('CollectionProvider', () {
    test('mulai kosong saat belum ada data tersimpan', () async {
      final provider = CollectionProvider();
      await provider.loadCollection();

      expect(provider.isLoaded, isTrue);
      expect(provider.isEmpty, isTrue);
      expect(provider.ownedCount, 0);
      expect(provider.favoriteCount, 0);
      expect(provider.all, isEmpty);
    });

    test(
      'toggleOwned menambah, menghapus, dan menyimpan secara persisten',
      () async {
        final provider = CollectionProvider();
        await provider.loadCollection();

        expect(await provider.toggleOwned(sample(25)), isTrue);
        expect(provider.isOwned(25), isTrue);
        expect(provider.ownedCount, 1);

        // Simulasi aplikasi dibuka ulang.
        final reloaded = CollectionProvider();
        await reloaded.loadCollection();
        expect(reloaded.isOwned(25), isTrue);
        expect(reloaded.owned, [sample(25)]);

        // Toggle lagi untuk menghapus.
        expect(await reloaded.toggleOwned(sample(25)), isFalse);
        expect(reloaded.isOwned(25), isFalse);
        expect(reloaded.ownedCount, 0);
      },
    );

    test(
      'toggleFavorite menambah, menghapus, dan menyimpan secara persisten',
      () async {
        final provider = CollectionProvider();
        await provider.loadCollection();

        expect(await provider.toggleFavorite(sample(1)), isTrue);
        expect(provider.isFavorite(1), isTrue);
        expect(provider.favoriteCount, 1);

        final reloaded = CollectionProvider();
        await reloaded.loadCollection();
        expect(reloaded.isFavorite(1), isTrue);
        expect(reloaded.favorites, [sample(1)]);

        expect(await reloaded.toggleFavorite(sample(1)), isFalse);
        expect(reloaded.isFavorite(1), isFalse);
        expect(reloaded.favoriteCount, 0);
      },
    );

    test('status owned dan favorite independen serta all menggabungkan tanpa duplikat', () async {
      final provider = CollectionProvider();
      await provider.loadCollection();

      await provider.toggleOwned(sample(4));
      await provider.toggleOwned(sample(25));
      await provider.toggleFavorite(sample(25));
      await provider.toggleFavorite(sample(7));

      expect(provider.isOwned(4), isTrue);
      expect(provider.isFavorite(4), isFalse);
      expect(provider.isOwned(25), isTrue);
      expect(provider.isFavorite(25), isTrue);
      expect(provider.isOwned(7), isFalse);
      expect(provider.isFavorite(7), isTrue);

      expect(provider.ownedCount, 2);
      expect(provider.favoriteCount, 2);
      expect(provider.all, [sample(4), sample(25), sample(7)]);
    });

    test('tidak membatasi jumlah koleksi lebih dari 6', () async {
      final provider = CollectionProvider();
      await provider.loadCollection();

      for (var id = 1; id <= 10; id++) {
        expect(await provider.toggleOwned(sample(id)), isTrue);
      }

      expect(provider.ownedCount, 10);
    });

    test('aman saat data lokal rusak (bukan JSON valid)', () async {
      SharedPreferences.setMockInitialValues({
        'collection_owned': 'bukan-json',
        'collection_favorites': '{rusak',
      });

      final provider = CollectionProvider();
      await provider.loadCollection();

      expect(provider.isLoaded, isTrue);
      expect(provider.isEmpty, isTrue);
    });
  });
}
