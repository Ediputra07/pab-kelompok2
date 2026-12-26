import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/pokemon_summary.dart';
import '../utils/pokemon_labels.dart';

/// Kartu ringkas satu Pokémon untuk ditampilkan di grid layar list.
///
/// Mendukung tiga gestur utama (F9):
/// - Ketuk ([onTap]): membuka halaman detail
/// - Ketuk dua kali ([onDoubleTap]): toggle status Favorit
/// - Tekan lama ([onLongPress]): toggle status Koleksi (Dimiliki)
class PokemonCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isOwned ? _ownedNavy : const Color(0xFFE2E8F0),
          width: isOwned ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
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
                          PokemonLabels.number(pokemon.id),
                          style: const TextStyle(
                            fontFamily: 'Spline Sans Mono',
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isOwned) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.check_circle,
                          size: 16,
                          color: _ownedNavy,
                        ),
                      ],
                    ],
                  ),
                  Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color: isFavorite ? _favoriteRed : _inactiveSlate,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: CachedNetworkImage(
                  imageUrl: pokemon.imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => Center(
                    child: Icon(
                      Icons.catching_pokemon,
                      size: 36,
                      color: const Color(0xFFE2E8F0),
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
              const SizedBox(height: 8),
              Text(
                PokemonLabels.formatName(pokemon.name),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Wix Madefor Display',
                  fontSize: 16,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
