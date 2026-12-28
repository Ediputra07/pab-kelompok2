import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_language.dart';
import '../models/pokemon_summary.dart';
import '../services/poke_api_service.dart';
import '../utils/pokemon_labels.dart';
import '../utils/type_colors.dart';

/// Kartu ringkas satu Pokémon untuk ditampilkan di grid layar list.
///
/// Mendukung tiga gestur utama (F9):
/// - Ketuk ([onTap]): membuka halaman detail
/// - Ketuk dua kali ([onDoubleTap]): toggle status Favorit
/// - Tekan lama ([onLongPress]): toggle status Koleksi (Dimiliki)
class PokemonCard extends StatefulWidget {
  const PokemonCard({
    super.key,
    required this.pokemon,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.isFavorite = false,
    this.isOwned = false,
  });

  static const Color _favoriteRed = Color(0xFFEF4444);
  static const Color _inactiveSlate = Color(0xFF64748B);
  static const Color _ownedNavy = Color(0xFF172554);

  final PokemonSummary pokemon;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
  final bool isFavorite;
  final bool isOwned;

  @override
  State<PokemonCard> createState() => _PokemonCardState();
}

class _PokemonCardState extends State<PokemonCard> {
  late final _api = context.read<PokeApiService?>() ?? PokeApiService.shared;
  String? _primaryType;

  @override
  void initState() {
    super.initState();
    _resolvePrimaryType();
  }

  @override
  void didUpdateWidget(covariant PokemonCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemon.id != widget.pokemon.id ||
        oldWidget.pokemon.primaryType != widget.pokemon.primaryType) {
      _resolvePrimaryType();
    }
  }

  void _resolvePrimaryType() {
    final known =
        widget.pokemon.primaryType ?? _api.cachedPrimaryType(widget.pokemon.id);
    _primaryType = known;
    if (known == null) {
      _loadPrimaryType(widget.pokemon.id);
    }
  }

  Future<void> _loadPrimaryType(int pokemonId) async {
    try {
      final type = await _api.fetchPrimaryType(pokemonId);
      if (!mounted || widget.pokemon.id != pokemonId || type == null) return;
      setState(() => _primaryType = type);
    } catch (_) {
      // Abaikan jika offline; kartu tetap memakai warna latar bawaan.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final palette = _primaryType != null ? paletteForType(_primaryType) : null;
    final imageBackground =
        palette?.bannerBackground ?? const Color(0xFFF8FAFC);

    return Card(
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: widget.isOwned
              ? PokemonCard._ownedNavy
              : const Color(0xFFE2E8F0),
          width: widget.isOwned ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        onLongPress: widget.onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          PokemonLabels.number(widget.pokemon.id),
                          style: const TextStyle(
                            fontFamily: 'Spline Sans Mono',
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (widget.isOwned) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.check_circle,
                          size: 16,
                          color: PokemonCard._ownedNavy,
                        ),
                      ],
                    ],
                  ),
                  Icon(
                    widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color: widget.isFavorite
                        ? PokemonCard._favoriteRed
                        : PokemonCard._inactiveSlate,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: imageBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: widget.pokemon.imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                      child: Icon(
                        Icons.catching_pokemon,
                        size: 36,
                        color: Color(0xFFE2E8F0),
                      ),
                    ),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(
                        Icons.catching_pokemon,
                        size: 44,
                        color: colorScheme.outline,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                PokemonLabels.formatName(widget.pokemon.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Wix Madefor Display',
                  fontSize: 15,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_primaryType != null && palette != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      color: palette.chipBackground,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      context.label(PokemonLabels.type(_primaryType!)),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.chipForeground,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
