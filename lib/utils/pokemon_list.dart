import '../models/pokemon_filter.dart';
import '../models/pokemon_summary.dart';
import 'pokemon_labels.dart';

/// Siapkan kata kunci sekali untuk seluruh daftar, termasuk pencarian di Panduan.
class PokemonSearch {
  PokemonSearch(String query)
    : _term = query.trim().toLowerCase().replaceFirst('#', '');

  final String _term;
  late final String? _number = int.tryParse(_term)?.toString();

  bool get isEmpty => _term.isEmpty;

  bool matches(PokemonSummary pokemon) {
    if (isEmpty) return false;
    final number = _number;
    if (number != null) return pokemon.id.toString().startsWith(number);
    return pokemon.name.contains(_term);
  }
}

/// Saring sebelum membagi halaman. Entri terbaru untuk ID yang sama dipakai.
List<PokemonSummary> filterPokemon(
  Iterable<PokemonSummary> items, {
  String query = '',
  PokemonGeneration? generation,
  PokemonSortOption sortOption = PokemonSortOption.numberAsc,
}) {
  final search = PokemonSearch(query);
  final byId = <int, PokemonSummary>{};
  for (final pokemon in items) {
    if (query.isNotEmpty && !search.matches(pokemon)) continue;
    if (generation != null && !generation.contains(pokemon.id)) continue;
    byId[pokemon.id] = pokemon;
  }

  final result = byId.values.toList();
  switch (sortOption) {
    case PokemonSortOption.numberAsc:
      result.sort((a, b) => a.id.compareTo(b.id));
    case PokemonSortOption.numberDesc:
      result.sort((a, b) => b.id.compareTo(a.id));
    case PokemonSortOption.nameAsc:
      result.sort((a, b) {
        final nameA = PokemonLabels.formatName(a.name).toLowerCase();
        final nameB = PokemonLabels.formatName(b.name).toLowerCase();
        final cmp = nameA.compareTo(nameB);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });
  }
  return result;
}
