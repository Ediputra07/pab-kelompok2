import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pokemon_summary.dart';
import '../providers/collection_provider.dart';
import '../services/poke_api_service.dart';
import '../widgets/pokemon_card.dart';
import 'detail/pokemon_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.apiService,
    required this.onOpenCollection,
    required this.onOpenMondex,
  });

  final VoidCallback onOpenCollection;
  final PokeApiService? apiService;
  final VoidCallback onOpenMondex;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PokeApiService _apiService;
  List<PokemonSummary> _featured = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PokeApiService();
    _loadFeatured();
  }

  @override
  void dispose() {
    if (widget.apiService == null) {
      _apiService.dispose();
    }
    super.dispose();
  }

  Future<void> _loadFeatured() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _apiService.fetchPage(offset: 0, limit: 6);
      if (!mounted) return;
      setState(() {
        _featured = items;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat daftar Pokémon.';
        _isLoading = false;
      });
    }
  }

  void _openDetail(PokemonSummary pokemon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PokemonDetailScreen(pokemon: pokemon, apiService: _apiService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final favorites = collection.favorites;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadFeatured,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, Pokémon Trainer!',
                  style: TextStyle(
                    fontFamily: 'Wix Madefor Display',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Siap menjelajahi dunia Pokémon?',
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: widget.onOpenMondex,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Color(0xFF64748B)),
                        SizedBox(width: 10),
                        Text(
                          'Cari Pokémon...',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.catching_pokemon,
                        iconColor: const Color(0xFFB91A24),
                        value: collection.ownedCount.toString(),
                        label: 'Dimiliki',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.favorite,
                        iconColor: const Color(0xFFEF4444),
                        value: '${favorites.length}',
                        label: 'Favorit',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Favorit Saya',
                  onSeeAll: widget.onOpenCollection,
                ),
                const SizedBox(height: 12),
                if (favorites.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'Belum ada Pokémon favorit. Tambahkan dari halaman detail!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  )
                else
                  _PokemonGrid(
                    items: favorites.take(2).toList(),
                    onTap: _openDetail,
                  ),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Rekomendasi',
                  onSeeAll: widget.onOpenMondex,
                ),
                const SizedBox(height: 12),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_errorMessage != null)
                  Center(
                    child: Column(
                      children: [
                        Text(_errorMessage!),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _loadFeatured,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                else if (_featured.isEmpty)
                  const Text('Belum ada rekomendasi.')
                else
                  _PokemonGrid(items: _featured, onTap: _openDetail),
                const SizedBox(height: 32),
                const Center(
                  child: Text(
                    'Data dari PokeAPI\n'
                    'Pokémon dan nama terkait adalah merek dagang Nintendo, '
                    'Game Freak, dan The Pokémon Company. '
                    'MonDex adalah proyek kuliah tanpa tujuan komersial.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Spline Sans Mono',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Wix Madefor Display',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: const Text(
            'Lihat semua',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB91A24),
            ),
          ),
        ),
      ],
    );
  }
}

class _PokemonGrid extends StatelessWidget {
  const _PokemonGrid({required this.items, required this.onTap});

  final List<PokemonSummary> items;
  final ValueChanged<PokemonSummary> onTap;

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final pokemon = items[index];

        return PokemonCard(
          pokemon: pokemon,
          isFavorite: collection.isFavorite(pokemon.id),
          isOwned: collection.isOwned(pokemon.id),
          onDoubleTap: () => collection.toggleFavorite(pokemon),
          onLongPress: () => collection.toggleOwned(pokemon),
          onTap: () => onTap(pokemon),
        );
      },
    );
  }
}
