import 'package:flutter/material.dart';

import '../app_language.dart';

import '../utils/pokemon_labels.dart';

class StatBar extends StatelessWidget {
  final String statName;
  final int value;

  const StatBar({super.key, required this.statName, required this.value});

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
    final clamped = value.clamp(0, _maxBaseStat);
    final ratio = clamped / _maxBaseStat;
    final barColor = _statColors[statName] ?? const Color(0xFF3B82F6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              context.label(PokemonLabels.stat(statName)),
              maxLines: 2,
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
              '$clamped',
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
  }
}
