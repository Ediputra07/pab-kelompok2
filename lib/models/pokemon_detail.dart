import '../utils/constants.dart';

/// Satu nilai stats dasar, misalnya HP 35.
class PokemonStat {
  const PokemonStat({required this.name, required this.value});

  factory PokemonStat.fromJson(Map<String, dynamic> json) {
    return PokemonStat(
      name: (json['stat'] as Map<String, dynamic>)['name'] as String,
      value: json['base_stat'] as int,
    );
  }

  final String name;
  final int value;
}

/// Satu kemampuan (ability), misalnya `static`.
class PokemonAbility {
  const PokemonAbility({required this.name, required this.isHidden});

  factory PokemonAbility.fromJson(Map<String, dynamic> json) {
    return PokemonAbility(
      name: (json['ability'] as Map<String, dynamic>)['name'] as String,
      isHidden: json['is_hidden'] as bool? ?? false,
    );
  }

  final String name;
  final bool isHidden;
}

/// Data lengkap dari endpoint `/pokemon/{id}`.
class PokemonDetail {
  const PokemonDetail({
    required this.id,
    required this.name,
    required this.heightDm,
    required this.weightHg,
    required this.types,
    required this.stats,
    required this.abilities,
    required this.imageUrl,
    this.cryUrl,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final sprites = json['sprites'] as Map<String, dynamic>? ?? {};
    final other = sprites['other'] as Map<String, dynamic>? ?? {};
    final artwork = other['official-artwork'] as Map<String, dynamic>? ?? {};
    final cries = json['cries'] as Map<String, dynamic>? ?? {};

    final typeList =
        (json['types'] as List<dynamic>).cast<Map<String, dynamic>>().toList()
          ..sort((a, b) => (a['slot'] as int).compareTo(b['slot'] as int));

    return PokemonDetail(
      id: id,
      name: json['name'] as String,
      heightDm: json['height'] as int,
      weightHg: json['weight'] as int,
      types: typeList
          .map((t) => (t['type'] as Map<String, dynamic>)['name'] as String)
          .toList(),
      stats: (json['stats'] as List<dynamic>)
          .map((s) => PokemonStat.fromJson(s as Map<String, dynamic>))
          .toList(),
      abilities: (json['abilities'] as List<dynamic>)
          .map((a) => PokemonAbility.fromJson(a as Map<String, dynamic>))
          .toList(),
      imageUrl:
          artwork['front_default'] as String? ?? ApiConstants.artworkUrl(id),
      cryUrl: cries['latest'] as String? ?? cries['legacy'] as String?,
    );
  }

  final int id;
  final String name;

  /// Tinggi dalam desimeter (satuan asli PokeAPI).
  final int heightDm;

  /// Berat dalam hektogram (satuan asli PokeAPI).
  final int weightHg;

  final List<String> types;
  final List<PokemonStat> stats;
  final List<PokemonAbility> abilities;
  final String imageUrl;

  /// URL suara Pokémon (.ogg). Bisa null untuk sebagian Pokémon.
  final String? cryUrl;

  double get heightM => heightDm / 10;
  double get weightKg => weightHg / 10;
  int get totalStats => stats.fold(0, (sum, s) => sum + s.value);
}
