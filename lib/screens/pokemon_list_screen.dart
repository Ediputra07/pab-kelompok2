import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app_language.dart';

import 'package:provider/provider.dart';

import '../models/pokemon_summary.dart';
import '../providers/collection_provider.dart';
import '../services/poke_api_service.dart';
import '../utils/constants.dart';
import '../utils/pokemon_labels.dart';
import '../widgets/pokemon_card.dart';
import '../widgets/pokemon_filter_sheet.dart';
import '../widgets/pokemon_search_bar.dart';
import '../widgets/pokemon_type_filter.dart';

/// Layar utama daftar Pokémon MonDex.
///
/// Mendukung:
/// - Infinite scroll dengan pagination (`ApiConstants.pageSize`)
/// - Pencarian nama, sebagian nama, atau nomor Pokédex dengan debounce
/// - Filter tipe Pokémon (18 tipe dalam bahasa Indonesia + opsi "Semua")
/// - Filter generasi (Gen I–IX) dan pengurutan (nomor naik/turun, nama A–Z)
///   melalui Bottom Sheet
/// - Pull-to-refresh, loading state, error state (Coba Lagi), dan empty state
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({
    super.key,
    this.apiService,
    this.collectionProvider,
    this.onPokemonTap,
    this.title = 'MonDex',
    this.showAppBar = true,
  });

  /// Opsional untuk dependency injection (mis. shared instance atau test).
  final PokeApiService? apiService;

  /// Opsional untuk menyambungkan provider koleksi (mis. dalam test standalone).
  final CollectionProvider? collectionProvider;

  /// Callback saat kartu Pokémon ditekan untuk navigasi ke layar detail.
  final void Function(PokemonSummary pokemon)? onPokemonTap;

  final String title;
  final bool showAppBar;

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  static const Duration _searchDebounceDuration = Duration(milliseconds: 450);
  static const double _scrollLoadThreshold = 300;
  static const Color _filterButtonNavy = Color(0xFF172554);
  static const Color _filterBadgeRed = Color(0xFFB91A24);

  late final PokeApiService _apiService;
  late final bool _ownsApiService;
  CollectionProvider? _providedCollection;
  CollectionProvider? _fallbackCollection;

  CollectionProvider get _collectionProvider =>
      widget.collectionProvider ??
      _providedCollection ??
      (_fallbackCollection ??= CollectionProvider()..loadCollection());

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  // Menyimpan daftar utama hasil pagination agar saat keluar dari mode
  // pencarian/filter, pengguna dapat kembali tanpa memuat ulang dari awal.
  List<PokemonSummary> _browseItems = [];
  bool _browseHasMore = true;

  // Menyimpan seluruh hasil tersaring & terurut ketika filter/pencarian/urutan
  // non-default aktif, agar infinite scroll dan pengurutan tetap konsisten.
  List<PokemonSummary> _filteredAllItems = [];
  List<PokemonSummary> _displayedPokemon = [];

  String _searchQuery = '';
  List<String> _types = const [];
  PokemonGeneration? _selectedGeneration;
  PokemonSortOption _sortOption = PokemonSortOption.numberAsc;

  int _nextOffset = 0;
  bool _hasMore = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _loadMoreErrorMessage;

  // Token untuk memastikan hasil request lama tidak menimpa state terbaru
  // ketika pengguna mengubah pencarian atau filter dengan cepat.
  int _requestToken = 0;

  bool get _isDefaultBrowseMode =>
      _searchQuery.isEmpty &&
      _types.isEmpty &&
      _selectedGeneration == null &&
      _sortOption == PokemonSortOption.numberAsc;

  bool get _hasAdvancedFilter =>
      _types.length > 1 ||
      _selectedGeneration != null ||
      _sortOption != PokemonSortOption.numberAsc;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? PokeApiService();
    _scrollController.addListener(_onScroll);
    _loadForCurrentMode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.collectionProvider == null) {
      try {
        _providedCollection = Provider.of<CollectionProvider>(
          context,
          listen: false,
        );
      } on ProviderNotFoundException {
        _providedCollection = null;
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _fallbackCollection?.dispose();
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    if (_errorMessage != null || _loadMoreErrorMessage != null) return;
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _scrollLoadThreshold) {
      _loadMore();
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      final normalized = value.trim();
      if (normalized == _searchQuery) return;
      setState(() {
        _searchQuery = normalized;
      });
      _scrollToTop();
      _loadForCurrentMode();
    });
  }

  void _onClearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    if (_searchQuery.isEmpty) return;
    setState(() {
      _searchQuery = '';
    });
    _scrollToTop();
    _loadForCurrentMode();
  }

  void _onTypeSelected(String? type) {
    _searchDebounce?.cancel();
    final pendingQuery = _searchController.text.trim();
    if (_types.length <= 1 &&
        type == _types.firstOrNull &&
        pendingQuery == _searchQuery) {
      return;
    }

    setState(() {
      _types = [?type];
      _searchQuery = pendingQuery;
    });
    _scrollToTop();
    _loadForCurrentMode();
  }

  Future<void> _openFilterSheet() async {
    _searchDebounce?.cancel();
    final pendingQuery = _searchController.text.trim();
    if (pendingQuery != _searchQuery) {
      setState(() {
        _searchQuery = pendingQuery;
      });
    }

    final result = await showPokemonFilterSheet(
      context,
      initialTypes: _types,
      initialGeneration: _selectedGeneration,
      initialSortOption: _sortOption,
    );
    if (!mounted || result == null) return;
    if (listEquals(_types, result.types) &&
        result.generation == _selectedGeneration &&
        result.sortOption == _sortOption) {
      return;
    }

    setState(() {
      _types = result.types;
      _selectedGeneration = result.generation;
      _sortOption = result.sortOption;
    });
    _scrollToTop();
    _loadForCurrentMode();
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _types = const [];
      _selectedGeneration = null;
      _sortOption = PokemonSortOption.numberAsc;
    });
    _scrollToTop();
    _loadForCurrentMode();
  }

  Future<void> _onRefresh() async {
    if (_isDefaultBrowseMode) {
      await _loadForCurrentMode(forceReloadBrowse: true, showLoading: false);
    } else {
      await _loadForCurrentMode(showLoading: false);
    }
  }

  Future<void> _loadForCurrentMode({
    bool forceReloadBrowse = false,
    bool showLoading = true,
  }) async {
    final token = ++_requestToken;

    if (_isDefaultBrowseMode && !forceReloadBrowse && _browseItems.isNotEmpty) {
      setState(() {
        _filteredAllItems = [];
        _displayedPokemon = List.of(_browseItems);
        _hasMore = _browseHasMore;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
        _loadMoreErrorMessage = null;
      });
      return;
    }

    setState(() {
      if (showLoading) {
        _isLoading = true;
      }
      _isLoadingMore = false;
      _errorMessage = null;
      _loadMoreErrorMessage = null;
    });

    try {
      if (_isDefaultBrowseMode) {
        final page = await _apiService.fetchPage(
          offset: 0,
          limit: ApiConstants.pageSize,
        );
        if (!mounted || token != _requestToken) return;

        final sorted = _deduplicateAndSort(page);
        final hasMore = page.length >= ApiConstants.pageSize;
        setState(() {
          _browseItems = sorted;
          _browseHasMore = hasMore;
          _filteredAllItems = [];
          _displayedPokemon = sorted;
          _nextOffset = page.length;
          _hasMore = hasMore;
          _isLoading = false;
        });
        return;
      }

      final List<PokemonSummary> pool;
      if (_types.isNotEmpty) {
        final lists = await Future.wait(_types.map(_apiService.fetchByType));
        if (lists.length == 1) {
          pool = lists.first;
        } else {
          final matchingIds = lists.last.map((item) => item.id).toSet();
          pool = lists.first
              .where((item) => matchingIds.contains(item.id))
              .toList();
        }
      } else if (_searchQuery.isNotEmpty &&
          _selectedGeneration == null &&
          _sortOption == PokemonSortOption.numberAsc) {
        pool = await _apiService.search(_searchQuery);
      } else {
        pool = await _apiService.fetchAllSpecies();
      }

      if (!mounted || token != _requestToken) return;

      final filtered = pool.where((pokemon) {
        if (_searchQuery.isNotEmpty &&
            !_matchesSearchQuery(pokemon, _searchQuery)) {
          return false;
        }
        if (_selectedGeneration != null &&
            !_selectedGeneration!.contains(pokemon.id)) {
          return false;
        }
        return true;
      }).toList();

      final sorted = _deduplicateAndSort(filtered);
      final initialPage = sorted.take(ApiConstants.pageSize).toList();
      setState(() {
        _filteredAllItems = sorted;
        _displayedPokemon = initialPage;
        _hasMore = initialPage.length < sorted.length;
        _isLoading = false;
      });
    } on PokeApiException catch (e) {
      if (!mounted || token != _requestToken) return;
      _handleLoadError(e.message, showLoading: showLoading);
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      _handleLoadError(
        context.label('Terjadi kesalahan saat memuat data Pokémon. Coba lagi.'),
        showLoading: showLoading,
      );
    }
  }

  void _handleLoadError(String message, {required bool showLoading}) {
    if (!showLoading && _displayedPokemon.isNotEmpty) {
      setState(() {
        _isLoading = false;
      });
      _showMessage(message);
      return;
    }

    setState(() {
      _isLoading = false;
      _errorMessage = message;
    });
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    if (!_isDefaultBrowseMode) {
      final nextSlice = _filteredAllItems
          .skip(_displayedPokemon.length)
          .take(ApiConstants.pageSize)
          .toList();
      if (nextSlice.isEmpty) {
        setState(() {
          _hasMore = false;
        });
        return;
      }
      setState(() {
        _displayedPokemon = [..._displayedPokemon, ...nextSlice];
        _hasMore = _displayedPokemon.length < _filteredAllItems.length;
      });
      return;
    }

    final token = _requestToken;
    final offset = _nextOffset;

    setState(() {
      _isLoadingMore = true;
      _loadMoreErrorMessage = null;
    });

    try {
      final page = await _apiService.fetchPage(
        offset: offset,
        limit: ApiConstants.pageSize,
      );
      if (!mounted || token != _requestToken) return;

      final merged = _deduplicateAndSort([..._browseItems, ...page]);
      final hasMore = page.length >= ApiConstants.pageSize;
      setState(() {
        _browseItems = merged;
        _browseHasMore = hasMore;
        _displayedPokemon = merged;
        _nextOffset = offset + page.length;
        _hasMore = hasMore;
        _isLoadingMore = false;
      });
    } on PokeApiException catch (e) {
      if (!mounted || token != _requestToken) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreErrorMessage = e.message;
      });
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreErrorMessage = 'Gagal memuat halaman berikutnya.';
      });
    }
  }

  List<PokemonSummary> _deduplicateAndSort(List<PokemonSummary> items) {
    final byId = <int, PokemonSummary>{};
    for (final pokemon in items) {
      byId[pokemon.id] = pokemon;
    }
    final result = byId.values.toList();
    switch (_sortOption) {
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

  bool _matchesSearchQuery(PokemonSummary pokemon, String rawQuery) {
    final q = rawQuery.trim().toLowerCase().replaceFirst('#', '');
    if (q.isEmpty) return true;

    final number = int.tryParse(q);
    if (number != null) {
      return pokemon.id.toString().startsWith(number.toString());
    }
    return pokemon.name.contains(q);
  }

  void _handlePokemonTap(PokemonSummary pokemon) {
    final callback = widget.onPokemonTap;
    if (callback != null) {
      callback(pokemon);
      return;
    }
    _showMessage(PokemonLabels.formatName(pokemon.name));
  }

  Future<void> _handleFavoriteToggle(PokemonSummary pokemon) async {
    final added = await _collectionProvider.toggleFavorite(pokemon);
    if (!mounted) return;
    final name = PokemonLabels.formatName(pokemon.name);
    _showMessage(
      added
          ? context.tr(
              '$name ditambahkan ke Favorit.',
              '$name added to Favorites.',
            )
          : context.tr(
              '$name dihapus dari Favorit.',
              '$name removed from Favorites.',
            ),
    );
  }

  Future<void> _handleOwnedToggle(PokemonSummary pokemon) async {
    final added = await _collectionProvider.toggleOwned(pokemon);
    if (!mounted) return;
    final name = PokemonLabels.formatName(pokemon.name);
    _showMessage(
      added
          ? context.tr(
              '$name ditambahkan ke Koleksi.',
              '$name added to Collection.',
            )
          : context.tr(
              '$name dihapus dari Koleksi.',
              '$name removed from Collection.',
            ),
    );
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.label(message))));
  }

  int _gridColumnCount(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Text(
                widget.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: SafeArea(
        top: !widget.showAppBar,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: PokemonSearchBar(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      onClear: _onClearSearch,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterButton(),
                ],
              ),
            ),
            PokemonTypeFilter(
              selectedType: _types.firstOrNull,
              onSelected: _onTypeSelected,
            ),
            if (!_isDefaultBrowseMode) _buildActiveStatusBar(),
            const SizedBox(height: 8),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return Tooltip(
      message: context.label('Filter & Urutkan'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: _filterButtonNavy,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: _openFilterSheet,
              borderRadius: BorderRadius.circular(16),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.tune, color: Colors.white, size: 20),
              ),
            ),
          ),
          if (_hasAdvancedFilter)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _filterBadgeRed,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveStatusBar() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final parts = <String>[];
    if (_types.isNotEmpty) {
      final selected = _types
          .map((type) => context.label(PokemonLabels.type(type)))
          .join(' + ');
      parts.add(context.tr('Tipe: $selected', 'Type: $selected'));
    }
    if (_selectedGeneration != null) {
      parts.add(_selectedGeneration!.label);
    }
    if (_sortOption != PokemonSortOption.numberAsc) {
      parts.add(
        context.tr('Urut: ', 'Sort: ') + context.label(_sortOption.shortLabel),
      );
    }
    if (_searchQuery.isNotEmpty) {
      parts.add('${context.tr('Cari: ', 'Search: ')}"$_searchQuery"');
    }

    final totalCount = _isDefaultBrowseMode
        ? _displayedPokemon.length
        : _filteredAllItems.length;
    final countLabel = _isLoading
        ? ''
        : context.tr(' • $totalCount hasil', ' • $totalCount results');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${parts.join(' · ')}$countLabel',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: _resetFilters,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text(context.label('Memuat daftar Pokémon...')),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildMessageState(
        icon: Icons.wifi_off_rounded,
        title: context.label('Gagal Memuat Data'),
        subtitle: context.label(_errorMessage!),
        actionLabel: context.label('Coba Lagi'),
        onAction: () =>
            _loadForCurrentMode(forceReloadBrowse: _isDefaultBrowseMode),
      );
    }

    if (_displayedPokemon.isEmpty) {
      final hasFilterOrSearch = !_isDefaultBrowseMode;
      return _buildMessageState(
        icon: Icons.search_off_rounded,
        title: context.label('Pokémon tidak ditemukan'),
        subtitle: hasFilterOrSearch
            ? context.label(
                'Coba kata kunci lain atau ubah filter yang dipilih.',
              )
            : context.label('Belum ada data Pokémon yang tersedia saat ini.'),
        actionLabel: hasFilterOrSearch
            ? context.label('Reset Pencarian & Filter')
            : context.label('Coba Lagi'),
        onAction: hasFilterOrSearch
            ? _resetFilters
            : () => _loadForCurrentMode(forceReloadBrowse: true),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _gridColumnCount(constraints.maxWidth);

          return CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.74,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final pokemon = _displayedPokemon[index];
                    return ListenableBuilder(
                      key: ValueKey(pokemon.id),
                      listenable: _collectionProvider,
                      builder: (context, _) {
                        return PokemonCard(
                          pokemon: pokemon,
                          isFavorite: _collectionProvider.isFavorite(
                            pokemon.id,
                          ),
                          isOwned: _collectionProvider.isOwned(pokemon.id),
                          onTap: () => _handlePokemonTap(pokemon),
                          onDoubleTap: () => _handleFavoriteToggle(pokemon),
                          onLongPress: () => _handleOwnedToggle(pokemon),
                        );
                      },
                    );
                  }, childCount: _displayedPokemon.length),
                ),
              ),
              SliverToBoxAdapter(child: _buildBottomFooter()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomFooter() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (_loadMoreErrorMessage != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          children: [
            Text(
              context.label(_loadMoreErrorMessage!),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _loadMore,
              icon: const Icon(Icons.refresh),
              label: Text(context.label('Coba Lagi')),
            ),
          ],
        ),
      );
    }

    if (!_hasMore &&
        _displayedPokemon.isNotEmpty &&
        (_isDefaultBrowseMode ||
            _filteredAllItems.length > ApiConstants.pageSize)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Text(
          context.tr(
            'Semua Pokémon sudah ditampilkan (${_displayedPokemon.length})',
            'All Pokémon shown (${_displayedPokemon.length})',
          ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    }

    return const SizedBox(height: 16);
  }

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 56, color: colorScheme.outline),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: onAction,
                        icon: const Icon(Icons.refresh),
                        label: Text(actionLabel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
