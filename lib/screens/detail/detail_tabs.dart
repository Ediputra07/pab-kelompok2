import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/evolution_stage.dart';
import '../../models/pokemon_detail.dart';
import '../../models/pokemon_species.dart';
import '../../models/pokemon_summary.dart';
import '../../utils/pokemon_labels.dart';

/// Palet warna untuk tiap tipe Pokémon (latar banner lembut + warna chip kontras).
class PokemonTypePalette {
  const PokemonTypePalette({
    required this.bannerBackground,
    required this.chipBackground,
    required this.chipForeground,
  });

  final Color bannerBackground;
  final Color chipBackground;
  final Color chipForeground;
}

const PokemonTypePalette _defaultPalette = PokemonTypePalette(
  bannerBackground: Color(0xFFF1F5F9),
  chipBackground: Color(0xFF475569),
  chipForeground: Colors.white,
);

const Map<String, PokemonTypePalette> _typePalettes = {
  'normal': PokemonTypePalette(
    bannerBackground: Color(0xFFF3F4EC),
    chipBackground: Color(0xFFA8A77A),
    chipForeground: Color(0xFF0F172A),
  ),
  'fire': PokemonTypePalette(
    bannerBackground: Color(0xFFFFEDD5),
    chipBackground: Color(0xFFC2410C),
    chipForeground: Colors.white,
  ),
  'water': PokemonTypePalette(
    bannerBackground: Color(0xFFDBEAFE),
    chipBackground: Color(0xFF1D4ED8),
    chipForeground: Colors.white,
  ),
  'grass': PokemonTypePalette(
    bannerBackground: Color(0xFFDCFCE7),
    chipBackground: Color(0xFF15803D),
    chipForeground: Colors.white,
  ),
  'electric': PokemonTypePalette(
    bannerBackground: Color(0xFFFEF3C7),
    chipBackground: Color(0xFFFACC15),
    chipForeground: Color(0xFF0F172A),
  ),
  'ice': PokemonTypePalette(
    bannerBackground: Color(0xFFE0F2FE),
    chipBackground: Color(0xFF7DD3FC),
    chipForeground: Color(0xFF0F172A),
  ),
  'fighting': PokemonTypePalette(
    bannerBackground: Color(0xFFFEE2E2),
    chipBackground: Color(0xFFB91C1C),
    chipForeground: Colors.white,
  ),
  'poison': PokemonTypePalette(
    bannerBackground: Color(0xFFF3E8FF),
    chipBackground: Color(0xFF7E22CE),
    chipForeground: Colors.white,
  ),
  'ground': PokemonTypePalette(
    bannerBackground: Color(0xFFFEF3C7),
    chipBackground: Color(0xFFD97706),
    chipForeground: Color(0xFF0F172A),
  ),
  'flying': PokemonTypePalette(
    bannerBackground: Color(0xFFEDE9FE),
    chipBackground: Color(0xFF6D28D9),
    chipForeground: Colors.white,
  ),
  'psychic': PokemonTypePalette(
    bannerBackground: Color(0xFFFCE7F3),
    chipBackground: Color(0xFFBE185D),
    chipForeground: Colors.white,
  ),
  'bug': PokemonTypePalette(
    bannerBackground: Color(0xFFECFCCB),
    chipBackground: Color(0xFF4D7C0F),
    chipForeground: Colors.white,
  ),
  'rock': PokemonTypePalette(
    bannerBackground: Color(0xFFF5F5F4),
    chipBackground: Color(0xFF78716C),
    chipForeground: Colors.white,
  ),
  'ghost': PokemonTypePalette(
    bannerBackground: Color(0xFFEDE9FE),
    chipBackground: Color(0xFF5B21B6),
    chipForeground: Colors.white,
  ),
  'dragon': PokemonTypePalette(
    bannerBackground: Color(0xFFE0E7FF),
    chipBackground: Color(0xFF4338CA),
    chipForeground: Colors.white,
  ),
  'dark': PokemonTypePalette(
    bannerBackground: Color(0xFFE7E5E4),
    chipBackground: Color(0xFF44403C),
    chipForeground: Colors.white,
  ),
  'steel': PokemonTypePalette(
    bannerBackground: Color(0xFFE2E8F0),
    chipBackground: Color(0xFF475569),
    chipForeground: Colors.white,
  ),
  'fairy': PokemonTypePalette(
    bannerBackground: Color(0xFFFCE7F3),
    chipBackground: Color(0xFFF9A8D4),
    chipForeground: Color(0xFF0F172A),
  ),
};

PokemonTypePalette paletteForType(String? typeSlug) {
  if (typeSlug == null) return _defaultPalette;
  return _typePalettes[typeSlug] ?? _defaultPalette;
}

/// Kartu putih ber-border tipis mengikuti gaya kartu di Figma.
class DetailSectionCard extends StatelessWidget {
  const DetailSectionCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: child,
    );
  }
}

/// Tab Info: deskripsi, kategori, tinggi, berat, kemampuan, dan info spesies.
class PokemonAboutTab extends StatelessWidget {
  const PokemonAboutTab({
    super.key,
    required this.detail,
    required this.species,
  });

  final PokemonDetail detail;
  final PokemonSpecies? species;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = (species?.description ?? '').trim();
    final genus = (species?.genus ?? '').trim();

    final extraBadges = <String>[
      if (species?.isLegendary == true) 'Legendaris',
      if (species?.isMythical == true) 'Mitos',
      if (species?.habitat != null)
        'Habitat: ${PokemonLabels.formatName(species!.habitat!)}',
      if (species?.generation != null)
        PokemonLabels.formatName(species!.generation!),
    ];

    return DetailSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Pokémon',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          if (genus.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              genus,
              style: theme.textTheme.labelMedium?.copyWith(
                color: const Color(0xFF475569),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            description.isNotEmpty
                ? description
                : 'Deskripsi untuk Pokémon ini belum tersedia.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF334155),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.straighten_rounded,
                  label: 'Tinggi',
                  value: '${detail.heightM.toStringAsFixed(1)} m',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  icon: Icons.scale_outlined,
                  label: 'Berat',
                  value: '${detail.weightKg.toStringAsFixed(1)} kg',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Kemampuan',
            style: theme.textTheme.labelMedium?.copyWith(
              color: const Color(0xFF475569),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (detail.abilities.isEmpty)
            Text(
              '-',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: detail.abilities.map((ability) {
                final name = PokemonLabels.formatName(ability.name);
                final label = ability.isHidden ? '$name (Tersembunyi)' : name;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          if (extraBadges.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: extraBadges
                  .map(
                    (text) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        text,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF475569)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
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

/// Tab Stats: daftar statistik dasar dengan progress bar berwarna dan total.
class PokemonStatsTab extends StatelessWidget {
  const PokemonStatsTab({super.key, required this.detail});

  final PokemonDetail detail;

  static const int _maxBaseStat = 255;

  static const Map<String, Color> _statColors = {
    'hp': Color(0xFFEF4444),
    'attack': Color(0xFFF97316),
    'defense': Color(0xFFEAB308),
    'special-attack': Color(0xFF3B82F6),
    'special-defense': Color(0xFF84CC16),
    'speed': Color(0xFF22C55E),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DetailSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Statistik Dasar',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Total: ${detail.totalStats}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF3730A3),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (detail.stats.isEmpty)
            Text(
              'Data statistik tidak tersedia.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF475569),
              ),
            )
          else
            ...detail.stats.map((stat) {
              final ratio = (stat.value / _maxBaseStat).clamp(0.0, 1.0);
              final barColor =
                  _statColors[stat.name] ?? const Color(0xFF3B82F6);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 132,
                      child: Text(
                        PokemonLabels.stat(stat.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${stat.value}',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

/// Tab Evolusi: rantai evolusi dengan penanda Pokémon aktif dan navigasi tap.
class PokemonEvolutionTab extends StatelessWidget {
  const PokemonEvolutionTab({
    super.key,
    required this.currentPokemonId,
    required this.stages,
    required this.onSelectPokemon,
  });

  final int currentPokemonId;
  final List<EvolutionStage> stages;
  final void Function(PokemonSummary pokemon) onSelectPokemon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (stages.isEmpty) {
      return DetailSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evolusi',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Data rantai evolusi tidak tersedia untuk Pokémon ini.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF475569),
              ),
            ),
          ],
        ),
      );
    }

    // Kelompokkan per tahap agar cabang seperti Eevee tidak meluber ke samping.
    final grouped = <int, List<EvolutionStage>>{};
    for (final stage in stages) {
      grouped.putIfAbsent(stage.stage, () => []).add(stage);
    }
    final sortedLevels = grouped.keys.toList()..sort();

    final isLinear = sortedLevels.every((k) => grouped[k]!.length == 1);

    return DetailSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Evolusi',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          if (stages.length == 1)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _EvolutionNodeTile(
                    stage: stages.first,
                    isCurrent: stages.first.id == currentPokemonId,
                    onTap: null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pokémon ini tidak memiliki evolusi.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            )
          else if (isLinear)
            Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 0; i < sortedLevels.length; i++) ...[
                      if (i > 0)
                        _EvolutionConnector(
                          label: _conditionText(
                            grouped[sortedLevels[i]]!.first,
                          ),
                        ),
                      _EvolutionNodeTile(
                        stage: grouped[sortedLevels[i]]!.first,
                        isCurrent:
                            grouped[sortedLevels[i]]!.first.id ==
                            currentPokemonId,
                        onTap:
                            grouped[sortedLevels[i]]!.first.id ==
                                currentPokemonId
                            ? null
                            : () => onSelectPokemon(
                                PokemonSummary(
                                  id: grouped[sortedLevels[i]]!.first.id,
                                  name: grouped[sortedLevels[i]]!.first.name,
                                ),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < sortedLevels.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Icon(
                        Icons.arrow_downward,
                        size: 20,
                        color: Color(0xFF475569),
                      ),
                    ),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: grouped[sortedLevels[i]]!.map((stage) {
                        final isCurrent = stage.id == currentPokemonId;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _EvolutionNodeTile(
                              stage: stage,
                              isCurrent: isCurrent,
                              onTap: isCurrent
                                  ? null
                                  : () => onSelectPokemon(
                                      PokemonSummary(
                                        id: stage.id,
                                        name: stage.name,
                                      ),
                                    ),
                            ),
                            if (i > 0 && _conditionText(stage).isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                _conditionText(stage),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  String _conditionText(EvolutionStage stage) {
    if (stage.minLevel != null) {
      return 'Lv. ${stage.minLevel}';
    }
    if (stage.item != null) {
      return PokemonLabels.formatName(stage.item!);
    }
    if (stage.trigger != null) {
      return PokemonLabels.formatName(stage.trigger!);
    }
    return '';
  }
}

class _EvolutionConnector extends StatelessWidget {
  const _EvolutionConnector({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_forward, size: 18, color: Color(0xFF475569)),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 68),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EvolutionNodeTile extends StatelessWidget {
  const _EvolutionNodeTile({
    required this.stage,
    required this.isCurrent,
    required this.onTap,
  });

  final EvolutionStage stage;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const activeRed = Color(0xFFB91C1C);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCurrent
                  ? const Color(0xFFFEF2F2)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isCurrent ? activeRed : const Color(0xFFE2E8F0),
                width: isCurrent ? 1.8 : 1,
              ),
            ),
            child: CachedNetworkImage(
              imageUrl: stage.imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) =>
                  const Icon(Icons.catching_pokemon, color: Color(0xFF94A3B8)),
              errorWidget: (context, url, error) =>
                  const Icon(Icons.catching_pokemon, color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            PokemonLabels.formatName(stage.name),
            style: theme.textTheme.labelMedium?.copyWith(
              color: isCurrent ? activeRed : const Color(0xFF0F172A),
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
