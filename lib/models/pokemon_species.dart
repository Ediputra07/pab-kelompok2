/// Data dari endpoint `/pokemon-species/{id}`: deskripsi dan info evolusi.
class PokemonSpecies {
  const PokemonSpecies({
    required this.id,
    required this.description,
    required this.genus,
    required this.evolutionChainUrl,
    required this.isLegendary,
    required this.isMythical,
    this.habitat,
    this.generation,
  });

  /// PokeAPI tidak punya teks berbahasa Indonesia, jadi diambil versi Inggris.
  factory PokemonSpecies.fromJson(
    Map<String, dynamic> json, {
    String lang = 'en',
  }) {
    String? pick(List<dynamic>? entries, String field) {
      for (final entry in entries ?? const []) {
        final map = entry as Map<String, dynamic>;
        final language = map['language'] as Map<String, dynamic>;
        if (language['name'] == lang) return map[field] as String?;
      }
      return null;
    }

    final rawText = pick(json['flavor_text_entries'] as List?, 'flavor_text');

    return PokemonSpecies(
      id: json['id'] as int,
      description: _cleanText(rawText ?? ''),
      genus: pick(json['genera'] as List?, 'genus') ?? '',
      evolutionChainUrl:
          (json['evolution_chain'] as Map<String, dynamic>?)?['url'] as String?,
      isLegendary: json['is_legendary'] as bool? ?? false,
      isMythical: json['is_mythical'] as bool? ?? false,
      habitat: (json['habitat'] as Map<String, dynamic>?)?['name'] as String?,
      generation:
          (json['generation'] as Map<String, dynamic>?)?['name'] as String?,
    );
  }

  final int id;
  final String description;
  final String genus;
  final String? evolutionChainUrl;
  final bool isLegendary;
  final bool isMythical;
  final String? habitat;
  final String? generation;

  /// Teks dari PokeAPI berisi baris baru dan karakter form feed.
  static String _cleanText(String text) => text
      .replaceAll(RegExp(r'[\n\f\r]+'), ' ')
      .replaceAll(RegExp(r' +'), ' ')
      .trim();
}
