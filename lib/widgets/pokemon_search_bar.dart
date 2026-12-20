import 'package:flutter/material.dart';

/// Kolom pencarian Pokémon berdasarkan nama atau nomor Pokédex.
class PokemonSearchBar extends StatelessWidget {
  const PokemonSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.hintText = 'Cari nama atau nomor (#025)...',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;

        return SearchBar(
          controller: controller,
          hintText: hintText,
          leading: const Icon(Icons.search),
          trailing: [
            if (hasText)
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close),
                tooltip: 'Hapus pencarian',
              ),
          ],
          onChanged: onChanged,
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(
            colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12),
          ),
          constraints: const BoxConstraints(minHeight: 48),
        );
      },
    );
  }
}
