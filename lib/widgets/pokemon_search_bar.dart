import 'package:flutter/material.dart';

import '../app_language.dart';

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
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;

        return SearchBar(
          controller: controller,
          hintText: context.label(hintText),
          leading: const Icon(Icons.search),
          trailing: [
            if (hasText)
              IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close),
                tooltip: context.label('Hapus pencarian'),
              ),
          ],
          onChanged: onChanged,
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: const WidgetStatePropertyAll(Colors.white),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: Color(0xFFE2E8F0)),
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
