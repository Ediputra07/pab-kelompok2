import 'dart:convert';

import '../utils/constants.dart';
import '../utils/id_from_url.dart';

/// Data ringkas untuk satu item di layar list dan hasil pencarian.
class PokemonSummary {
  const PokemonSummary({
    required this.id,
    required this.name,
    this.primaryType,
  });

  /// Dari item `results` endpoint list: `{"name": ..., "url": ...}`.
  factory PokemonSummary.fromJson(Map<String, dynamic> json) {
    return PokemonSummary(
      id: idFromUrl(json['url'] as String),
      name: json['name'] as String,
    );
  }

  /// Dari penyimpanan lokal (`SharedPreferences`): `{"id": ..., "name": ...}`.
  factory PokemonSummary.fromLocalJson(Map<String, dynamic> json) {
    return PokemonSummary(
      id: json['id'] as int,
      name: json['name'] as String,
      primaryType: json['primaryType'] as String?,
    );
  }

  /// Pulihkan entri valid dari penyimpanan lama tanpa menggandakan ID.
  static List<PokemonSummary> decodeLocalList(Object? raw) {
    if (raw is! String || raw.isEmpty) return const [];

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const [];
    }
    if (decoded is! List) return const [];

    final result = <PokemonSummary>[];
    final seen = <int>{};
    for (final item in decoded) {
      if (item case {'id': int id, 'name': String name}
          when id > 0 && name.trim().isNotEmpty) {
        if (seen.add(id)) {
          result.add(PokemonSummary(id: id, name: name));
        }
      }
    }
    return result;
  }

  final int id;
  final String name;
  final String? primaryType;

  String get imageUrl => ApiConstants.artworkUrl(id);

  /// Untuk disimpan ke penyimpanan lokal (`SharedPreferences`).
  Map<String, dynamic> toLocalJson() => {
    'id': id,
    'name': name,
    if (primaryType != null) 'primaryType': primaryType,
  };

  @override
  bool operator ==(Object other) =>
      other is PokemonSummary && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
