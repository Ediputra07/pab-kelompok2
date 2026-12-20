import 'package:flutter/material.dart';

import '../utils/pokemon_labels.dart';

/// Deretan chip horizontal untuk menyaring daftar berdasarkan tipe Pokémon.
///
/// Nilai `null` menandakan opsi "Semua". Nilai selain `null` adalah slug
/// tipe berbahasa Inggris (misalnya `fire`, `water`, `electric`) sesuai
/// parameter `PokeApiService.fetchByType`.
class PokemonTypeFilter extends StatelessWidget {
  const PokemonTypeFilter({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  final String? selectedType;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final types = PokemonLabels.types.keys.toList(growable: false);

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: types.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedType == null;
            return ChoiceChip(
              label: const Text('Semua'),
              selected: isSelected,
              showCheckmark: true,
              onSelected: (_) => onSelected(null),
            );
          }

          final typeSlug = types[index - 1];
          final isSelected = selectedType == typeSlug;
          return ChoiceChip(
            label: Text(PokemonLabels.type(typeSlug)),
            selected: isSelected,
            showCheckmark: true,
            onSelected: (selected) {
              // Jika chip aktif ditekan lagi, kembali ke "Semua".
              onSelected(selected ? typeSlug : null);
            },
          );
        },
      ),
    );
  }
}
