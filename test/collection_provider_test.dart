import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/providers/collection_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'collection_store.dart';

void main() {
  late CollectionStore store;
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    store = CollectionStore();
  });

  PokemonSummary sample(int id) => PokemonSummary(id: id, name: 'pokemon-$id');

  group('CollectionProvider', () {
    test(
      'penyimpanan gagal dibaca: cegah perubahan sebelum kedua daftar siap',
      () async {
        final original = CollectionProvider();
        await original.loadCollection();
        await original.toggleOwned(sample(7));
        await original.toggleFavorite(sample(25));

        SharedPreferences.resetStatic();
        store.failReads = true;
        final provider = CollectionProvider();
        await provider.loadCollection();
        expect(provider.isLoaded, isFalse);

        store.failReads = false;
        await expectLater(
          provider.toggleOwned(sample(1)),
          throwsA(isA<CollectionSaveException>()),
        );
        await expectLater(
          provider.toggleFavorite(sample(1)),
          throwsA(isA<CollectionSaveException>()),
        );
        await provider.loadCollection();
        expect(provider.isLoaded, isTrue);
        expect(provider.owned, [sample(7)]);
        expect(provider.favorites, [sample(25)]);
        expect(await provider.toggleFavorite(sample(1)), isTrue);
      },
    );

    test('gagal menambah favorit tidak mengubah kartu atau cache', () async {
      final provider = CollectionProvider();
      await provider.loadCollection();
      var changes = 0;
      provider.addListener(() => changes++);
      store.failNextWrite = true;

      await expectLater(
        provider.toggleFavorite(sample(25)),
        throwsA(isA<CollectionSaveException>()),
      );

      expect(provider.favorites, isEmpty);
      expect(changes, 0);
      final reloaded = CollectionProvider();
      await reloaded.loadCollection();
      expect(reloaded.favorites, isEmpty);
      expect(await provider.toggleFavorite(sample(25)), isTrue);
    });

    test(
      'gagal menghapus tidak menghilangkan item saat aksi berikutnya masuk',
      () async {
        final provider = CollectionProvider();
        await provider.loadCollection();
        await provider.toggleOwned(sample(1));
        store.throwNextWrite = true;

        final first = provider.toggleOwned(sample(1));
        final second = provider.toggleOwned(sample(7));
        await expectLater(first, throwsA(isA<CollectionSaveException>()));
        expect(await second, isTrue);
        expect(provider.owned, [sample(1), sample(7)]);
        final reloaded = CollectionProvider();
        await reloaded.loadCollection();
        expect(reloaded.owned, provider.owned);
      },
    );

    test('abaikan nilai preferensi lama yang bukan teks JSON', () async {
      SharedPreferences.setMockInitialValues({
        'collection_owned': 1,
        'collection_favorites':
            '[{"id":0,"name":"kosong"},{"id":7,"name":"  "},'
            '{"id":25,"name":"pokemon-25"}]',
      });

      final provider = CollectionProvider();
      await provider.loadCollection();

      expect(provider.isLoaded, isTrue);
      expect(provider.owned, isEmpty);
      expect(provider.favorites, [sample(25)]);
    });

    test('tetap memuat koleksi saat struktur data lokal keliru', () async {
      SharedPreferences.setMockInitialValues({
        'collection_owned': '{"id":25}',
        'collection_favorites':
            '[null,{"id":1,"name":"pokemon-1"},{"id":"7"},'
            '{"id":1,"name":"pokemon-1"},{"id":25,"name":"pokemon-25"}]',
      });

      final provider = CollectionProvider();
      await provider.loadCollection();

      expect(provider.isLoaded, isTrue);
      expect(provider.owned, isEmpty);
      expect(provider.favorites, [sample(1), sample(25)]);
      await provider.toggleFavorite(sample(7));
      final reloaded = CollectionProvider();
      await reloaded.loadCollection();
      expect(reloaded.favorites, [sample(1), sample(25), sample(7)]);
    });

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
