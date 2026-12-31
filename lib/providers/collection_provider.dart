import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pokemon_summary.dart';

enum _LoadStatus { loading, ready, failed }

/// Menyimpan dan mengelola koleksi Pokémon pengguna secara lokal
/// dengan dua status: **Dimiliki** (owned) dan **Favorit** (favorites).
class CollectionProvider extends ChangeNotifier {
  static const String _ownedKey = 'collection_owned';
  static const String _favoritesKey = 'collection_favorites';

  final List<PokemonSummary> _owned = [];
  final List<PokemonSummary> _favorites = [];
  _LoadStatus _status = _LoadStatus.loading;
  bool _disposed = false;
  Completer<void>? _pendingSave;

  List<PokemonSummary> get owned => List.unmodifiable(_owned);
  List<PokemonSummary> get favorites => List.unmodifiable(_favorites);

  /// Gabungan unik Pokémon yang dimiliki atau difavoritkan.
  List<PokemonSummary> get all {
    final seenIds = <int>{};
    final combined = <PokemonSummary>[];
    for (final pokemon in [..._owned, ..._favorites]) {
      if (seenIds.add(pokemon.id)) {
        combined.add(pokemon);
      }
    }
    return List.unmodifiable(combined);
  }

  int get ownedCount => _owned.length;
  int get favoriteCount => _favorites.length;
  bool get isLoaded => _status == _LoadStatus.ready;
  bool get loadFailed => _status == _LoadStatus.failed;
  bool get isEmpty => _owned.isEmpty && _favorites.isEmpty;

  bool isOwned(int id) => _owned.any((p) => p.id == id);
  bool isFavorite(int id) => _favorites.any((p) => p.id == id);

  /// Memuat daftar dimiliki dan favorit dari `SharedPreferences`.
  Future<void> loadCollection() async {
    if (loadFailed) {
      _status = _LoadStatus.loading;
      notifyListeners();
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final owned = PokemonSummary.decodeLocalList(prefs.get(_ownedKey));
      final favorites = PokemonSummary.decodeLocalList(
        prefs.get(_favoritesKey),
      );

      _owned
        ..clear()
        ..addAll(owned);
      _favorites
        ..clear()
        ..addAll(favorites);
      _status = _LoadStatus.ready;
    } on Exception {
      _status = _LoadStatus.failed;
    }
    if (!_disposed) notifyListeners();
  }

  /// Mengubah status dimiliki. Mengembalikan `true` jika kini dimiliki, `false` jika dihapus.
  Future<bool> toggleOwned(PokemonSummary pokemon) =>
      _toggleItem(_owned, _ownedKey, pokemon);

  /// Mengubah status favorit. Mengembalikan `true` jika kini favorit, `false` jika dihapus.
  Future<bool> toggleFavorite(PokemonSummary pokemon) =>
      _toggleItem(_favorites, _favoritesKey, pokemon);

  Future<bool> _toggleItem(
    List<PokemonSummary> list,
    String key,
    PokemonSummary pokemon,
  ) async {
    // Daftar kosong saat pembacaan gagal bisa menimpa data lama.
    if (!isLoaded) throw const CollectionSaveException(notReady: true);

    // Ketukan berikutnya harus memakai hasil terakhir yang berhasil disimpan.
    final previous = _pendingSave;
    final done = Completer<void>();
    _pendingSave = done;
    try {
      if (previous != null) await previous.future;
      final next = List.of(list);
      final index = next.indexWhere((p) => p.id == pokemon.id);
      if (index == -1) {
        next.add(pokemon);
      } else {
        next.removeAt(index);
      }

      try {
        await _saveList(key, next);
      } on Exception {
        throw const CollectionSaveException();
      }

      list
        ..clear()
        ..addAll(next);
      if (!_disposed) notifyListeners();
      return index == -1;
    } finally {
      if (_pendingSave == done) _pendingSave = null;
      done.complete();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> _saveList(String key, List<PokemonSummary> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((p) => p.toLocalJson()).toList());
    try {
      if (!await prefs.setString(key, encoded)) {
        throw const CollectionSaveException();
      }
    } on Exception {
      // SharedPreferences memperbarui cache sebelum penulisan selesai.
      await prefs.reload();
      rethrow;
    }
  }
}

class CollectionSaveException implements Exception {
  const CollectionSaveException({this.notReady = false});

  final bool notReady;
}
