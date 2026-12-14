import '../utils/constants.dart';
import '../utils/id_from_url.dart';

/// Data ringkas untuk satu item di layar list dan hasil pencarian.
class PokemonSummary {
  const PokemonSummary({required this.id, required this.name});

  /// Dari item `results` endpoint list: `{"name": ..., "url": ...}`.
  factory PokemonSummary.fromJson(Map<String, dynamic> json) {
    return PokemonSummary(
      id: idFromUrl(json['url'] as String),
      name: json['name'] as String,
    );
  }

  final int id;
  final String name;

  String get imageUrl => ApiConstants.artworkUrl(id);

  @override
  bool operator ==(Object other) =>
      other is PokemonSummary && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
