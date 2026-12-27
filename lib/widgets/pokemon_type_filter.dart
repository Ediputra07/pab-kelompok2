import 'package:flutter/material.dart';

import '../app_language.dart';

import '../utils/pokemon_labels.dart';
import '../utils/type_colors.dart';

/// Deretan chip horizontal untuk menyaring daftar berdasarkan tipe Pokémon.
///
/// Ketuk lagi untuk melepas satu tipe. Pilihan ketiga mengganti yang terlama.
class PokemonTypeFilter extends StatelessWidget {
  const PokemonTypeFilter({
    super.key,
    required this.selectedTypes,
    required this.onSelected,
  });

  final List<String> selectedTypes;
  final ValueChanged<List<String>> onSelected;

  void _toggle(String type) {
    final next = [...selectedTypes];
    if (!next.remove(type)) {
      if (next.length == 2) next.removeAt(0);
      next.add(type);
    }
    onSelected(next);
  }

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
            return _FilterPill(
              label: context.label('Semua'),
              isSelected: selectedTypes.isEmpty,
              onTap: () => onSelected(const []),
            );
          }

          final typeSlug = types[index - 1];
          final isSelected = selectedTypes.contains(typeSlug);
          return _FilterPill(
            label: context.label(PokemonLabels.type(typeSlug)),
            dotColor: TypeColors.of(typeSlug),
            isSelected: isSelected,
            onTap: () => _toggle(typeSlug),
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: ShapeDecoration(
            color: isSelected ? const Color(0xFF172554) : Colors.white,
            shape: StadiumBorder(
              side: BorderSide(
                color: isSelected
                    ? const Color(0xFF172554)
                    : const Color(0xFFE2E8F0),
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
