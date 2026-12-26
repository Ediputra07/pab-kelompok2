import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pokemon_summary.dart';
import '../providers/collection_provider.dart';
import '../utils/pokemon_labels.dart';

/// Daftar gabungan Pokémon yang dimiliki atau ditandai sebagai favorit.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({
    super.key,
    required this.onOpenMondex,
    required this.onPokemonTap,
  });

  final VoidCallback onOpenMondex;
  final void Function(PokemonSummary pokemon) onPokemonTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final collection = context.watch<CollectionProvider>();
    final items = collection.all;

    return Scaffold(
      appBar: AppBar(title: const Text('Collection')),
      body: SafeArea(
        child: !collection.isLoaded
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.collections_bookmark_outlined,
                            size: 36,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Koleksi Masih Kosong',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ketuk dua kali kartu untuk menandai favorit atau tekan lama untuk menambahkan ke koleksi.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: onOpenMondex,
                          icon: const Icon(Icons.catching_pokemon),
                          label: const Text('Cari Pokémon di Mondex'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(220, 48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final pokemon = items[index];
                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    child: ListTile(
                      minVerticalPadding: 12,
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        child: Text('${pokemon.id}'),
                      ),
                      title: Text(PokemonLabels.formatName(pokemon.name)),
                      subtitle: Text(PokemonLabels.number(pokemon.id)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => onPokemonTap(pokemon),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
