import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pokemon_summary.dart';

/// Menyimpan dan mengelola koleksi Pokémon pengguna secara lokal
/// dengan dua status: **Dimiliki** (owned) dan **Favorit** (favorites).
class CollectionProvider extends ChangeNotifier {
  static const String _ownedKey = 'collection_owned';
  static const String _favoritesKey = 'collection_favorites';

  final List<PokemonSummary> _owned = [];
  final List<PokemonSummary> _favorites = [];
  bool _isLoaded = false;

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
  bool get isLoaded => _isLoaded;
  bool get isEmpty => _owned.isEmpty && _favorites.isEmpty;

  bool isOwned(int id) => _owned.any((p) => p.id == id);
  bool isFavorite(int id) => _favorites.any((p) => p.id == id);

  /// Memuat daftar dimiliki dan favorit dari `SharedPreferences`.
  Future<void> loadCollection() async {
    final prefs = await SharedPreferences.getInstance();

    _owned
      ..clear()
      ..addAll(_decodeList(prefs.getString(_ownedKey)));
    _favorites
      ..clear()
      ..addAll(_decodeList(prefs.getString(_favoritesKey)));

    _isLoaded = true;
    notifyListeners();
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
    final index = list.indexWhere((p) => p.id == pokemon.id);
    final added = index == -1;
    if (added) {
      list.add(pokemon);
    } else {
      list.removeAt(index);
    }

    notifyListeners();
    await _saveList(key, list);
    return added;
  }

  List<PokemonSummary> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) =>
                PokemonSummary.fromLocalJson(item as Map<String, dynamic>),
          )
          .toList();
    } on FormatException {
      // Abaikan data lokal yang rusak agar aplikasi tetap bisa berjalan.
      return const [];
    }
  }

  Future<void> _saveList(String key, List<PokemonSummary> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((p) => p.toLocalJson()).toList());
    await prefs.setString(key, encoded);
  }
}
