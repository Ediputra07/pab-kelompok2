import '../utils/constants.dart';
import '../utils/id_from_url.dart';

/// Satu tahap evolusi, sudah diratakan dari struktur pohon PokeAPI.
class EvolutionStage {
  const EvolutionStage({
    required this.id,
    required this.name,
    required this.stage,
    this.minLevel,
    this.trigger,
    this.item,
  });

  final int id;
  final String name;

  /// 0 = bentuk awal, 1 = evolusi pertama, dan seterusnya.
  final int stage;

  /// Syarat evolusi dari tahap sebelumnya (null untuk bentuk awal).
  final int? minLevel;
  final String? trigger;
  final String? item;

  String get imageUrl => ApiConstants.artworkUrl(id);

  /// Mengubah respons `/evolution-chain/{id}` menjadi list berurutan.
  /// Cabang (misalnya Eevee) tetap masuk, dengan `stage` yang sama.
  static List<EvolutionStage> fromChainJson(Map<String, dynamic> json) {
    final result = <EvolutionStage>[];

    void walk(Map<String, dynamic> node, int stage) {
      final species = node['species'] as Map<String, dynamic>;
      final details = (node['evolution_details'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      final first = details.isEmpty ? null : details.first;

      result.add(
        EvolutionStage(
          id: idFromUrl(species['url'] as String),
          name: species['name'] as String,
          stage: stage,
          minLevel: first?['min_level'] as int?,
          trigger:
              (first?['trigger'] as Map<String, dynamic>?)?['name'] as String?,
          item: (first?['item'] as Map<String, dynamic>?)?['name'] as String?,
        ),
      );

      for (final next in node['evolves_to'] as List<dynamic>? ?? const []) {
        walk(next as Map<String, dynamic>, stage + 1);
      }
    }

    walk(json['chain'] as Map<String, dynamic>, 0);
    return result;
  }
}
