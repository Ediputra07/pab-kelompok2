import 'package:flutter/material.dart';

import '../app_language.dart';

import 'package:provider/provider.dart';

import '../models/pokemon_summary.dart';
import '../utils/pokemon_labels.dart';
import '../providers/collection_provider.dart';
import '../services/poke_api_service.dart';
import '../widgets/collection_feedback.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/pokemon_card.dart';
import '../widgets/pokemon_type_filter.dart';
import '../widgets/error_view.dart';

enum _CollectionFilter {
  all('Semua'),
  favorites('Favorit'),
  owned('Dimiliki');

  const _CollectionFilter(this.label);
  final String label;
}

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({
    super.key,
    this.apiService,
    this.isActive = true,
    required this.onOpenMondex,
    required this.onPokemonTap,
  });

  final PokeApiService? apiService;
  final bool isActive;
  final VoidCallback onOpenMondex;
  final ValueChanged<PokemonSummary> onPokemonTap;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  _CollectionFilter _filter = _CollectionFilter.all;
  List<String> _types = const [];
  Set<int>? _matches;
  bool _loadingTypes = false;
  bool _typeError = false;

  Future<void> _selectTypes(List<String> types) async {
    setState(() {
      _types = types;
      _matches = null;
      _typeError = false;
      _loadingTypes = types.isNotEmpty;
    });
    if (types.isEmpty) return;
    try {
      final results = await _api.fetchByTypes(types);
      if (!mounted || types != _types) return;
      setState(() {
        _matches = results.map((p) => p.id).toSet();
        _loadingTypes = false;
      });
    } on Exception {
      if (!mounted || types != _types) return;
      setState(() {
        _typeError = true;
        _loadingTypes = false;
      });
    }
  }

  late final _api = widget.apiService ?? PokeApiService();

  // IndexedStack membuat semua tab saat aplikasi dibuka. Tunggu sampai tab ini tampil.
  late Future<int> _totalSpecies = _api.fetchSpeciesCount();

  @override
  void dispose() {
    if (widget.apiService == null) _api.dispose();
    super.dispose();
  }

  Widget _loadStatus(CollectionProvider collection) {
    if (collection.loadFailed) {
      return ErrorView(
        message: 'Koleksi di perangkat ini gagal dimuat.',
        onRetry: collection.loadCollection,
      );
    }
    return LoadingView(message: context.label('Memuat koleksi...'));
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final saved = switch (_filter) {
      _CollectionFilter.all => collection.all,
      _CollectionFilter.favorites => collection.favorites,
      _CollectionFilter.owned => collection.owned,
    };

    final items = _matches == null
        ? saved
        : saved.where((p) => _matches!.contains(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(context.label('Koleksi Saya'))),
      body: SafeArea(
        child: !collection.isLoaded
            ? _loadStatus(collection)
            : CustomScrollView(
                key: PageStorageKey(_filter),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    sliver: SliverList.list(
                      children: [
                        if (widget.isActive)
                          _ProgressCard(
                            owned: collection.ownedCount,
                            total: _totalSpecies,
                            onRetry: () => setState(() {
                              _totalSpecies = _api.fetchSpeciesCount();
                            }),
                          ),
                        const SizedBox(height: 16),
                        SegmentedButton<_CollectionFilter>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: Theme.of(context)
                                .colorScheme
                                .primary,
                            selectedForegroundColor: Colors.white,
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1E293B),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          segments: [
                            for (final filter in _CollectionFilter.values)
                              ButtonSegment(
                                value: filter,
                                label: Text(context.label(filter.label)),
                              ),
                          ],
                          selected: {_filter},
                          onSelectionChanged: (selection) {
                            setState(() => _filter = selection.single);
                          },
                        ),
                      ],
                    ),
                  ),
                  if (collection.all.isNotEmpty || _types.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PokemonTypeFilter(
                          selectedTypes: _types,
                          onSelected: _selectTypes,
                        ),
                      ),
                    ),
                  if (_types.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _types
                                    .map(
                                      (type) => context.label(
                                        PokemonLabels.type(type),
                                      ),
                                    )
                                    .join(' + '),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _selectTypes(const []),
                              icon: const Icon(Icons.close, size: 18),
                              label: Text(
                                context.tr('Hapus filter', 'Clear filters'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_loadingTypes)
                    const SliverToBoxAdapter(child: LoadingView())
                  else if (_typeError)
                    SliverToBoxAdapter(
                      child: ErrorView(
                        message: context.tr(
                          'Filter gagal dimuat. Periksa koneksi.',
                          'Could not load filters. Check your connection.',
                        ),
                        onRetry: () => _selectTypes(_types),
                      ),
                    )
                  else if (_types.isNotEmpty && items.isEmpty)
                    SliverToBoxAdapter(
                      child: EmptyView(
                        message: context.tr(
                          'Tidak ada yang cocok dengan tipe ini.',
                          'No matches for these types.',
                        ),
                      ),
                    )
                  else if (items.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            EmptyView(
                              message: switch (_filter) {
                                _CollectionFilter.all => context.label(
                                  'Koleksi masih kosong.\nKetuk dua kali kartu untuk menandai favorit atau tekan lama untuk menandai Pokémon yang dimiliki.',
                                ),
                                _CollectionFilter.favorites => context.label(
                                  'Belum ada favorit. Ketuk dua kali kartu untuk menambahkan favorit.',
                                ),
                                _CollectionFilter.owned => context.label(
                                  'Belum ada Pokémon yang dimiliki. Tekan lama kartu untuk menambahkannya.',
                                ),
                              },
                            ),
                            FilledButton.icon(
                              onPressed: widget.onOpenMondex,
                              icon: const Icon(Icons.search),
                              label: Text(
                                context.label('Cari Pokémon di Mondex'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 240,
                              mainAxisExtent: 236,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final pokemon = items[index];
                          return PokemonCard(
                            key: ValueKey(pokemon.id),
                            pokemon: pokemon,
                            isFavorite: collection.isFavorite(pokemon.id),
                            isOwned: collection.isOwned(pokemon.id),
                            onTap: () => widget.onPokemonTap(pokemon),
                            onDoubleTap: () => saveCollectionChange(
                              context,
                              collection.toggleFavorite(pokemon),
                            ),
                            onLongPress: () => saveCollectionChange(
                              context,
                              collection.toggleOwned(pokemon),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.owned,
    required this.total,
    required this.onRetry,
  });

  final int owned;
  final Future<int> total;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: FutureBuilder<int>(
          future: total,
          builder: (context, snapshot) {
            final count = snapshot.data ?? 0;
            final loading = snapshot.connectionState == ConnectionState.waiting;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.label('Progres koleksi'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  count > 0
                      ? context.tr(
                          '$owned dari $count spesies dimiliki',
                          '$owned of $count species owned',
                        )
                      : context.tr(
                          '$owned spesies dimiliki',
                          '$owned species owned',
                        ),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (loading || count > 0)
                  LinearProgressIndicator(
                    value: loading ? null : (owned / count).clamp(0.0, 1.0),
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  )
                else ...[
                  Text(
                    context.label(
                      'Total spesies belum tersedia. Koleksi tersimpan di HP.',
                    ),
                    style: TextStyle(color: Colors.white),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.label('Coba lagi')),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
