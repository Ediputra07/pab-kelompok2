import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pokemon_summary.dart';

/// Menyimpan dan mengelola daftar Tim Saya (maksimal 6 Pokémon) secara lokal.
class TeamProvider extends ChangeNotifier {
  static const int maxTeamSize = 6;
  static const String _storageKey = 'my_team';

  final List<PokemonSummary> _members = [];
  bool _isLoaded = false;

  List<PokemonSummary> get members => List.unmodifiable(_members);
  bool get isLoaded => _isLoaded;
  bool get isFull => _members.length >= maxTeamSize;
  bool get isEmpty => _members.isEmpty;
  int get count => _members.length;

  bool isInTeam(int id) => _members.any((p) => p.id == id);

  /// Memuat daftar tim dari `SharedPreferences` saat aplikasi dibuka.
  Future<void> loadTeam() async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } on Exception {
      // Tim lama ikut dimuat saat startup. Biarkan status belum siap agar bisa dicoba lagi.
      return;
    }
    final saved = PokemonSummary.decodeLocalList(prefs.get(_storageKey));
    _members
      ..clear()
      ..addAll(saved.take(maxTeamSize));

    _isLoaded = true;
    notifyListeners();
  }

  /// Menambahkan Pokémon ke tim. Mengembalikan `false` jika sudah ada atau tim penuh.
  Future<bool> addPokemon(PokemonSummary pokemon) async {
    if (isInTeam(pokemon.id) || isFull) {
      return false;
    }

    _members.add(pokemon);
    notifyListeners();
    await _saveTeam();
    return true;
  }

  /// Menghapus Pokémon dari tim berdasarkan `id`.
  Future<void> removePokemon(int id) async {
    final before = _members.length;
    _members.removeWhere((p) => p.id == id);
    if (_members.length == before) {
      return;
    }

    notifyListeners();
    await _saveTeam();
  }

  Future<void> _saveTeam() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_members.map((p) => p.toLocalJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
