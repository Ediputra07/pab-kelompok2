import 'package:flutter/material.dart';

import '../utils/pokemon_labels.dart';

class StatBar extends StatelessWidget {
  final String statName;
  final int value;

  const StatBar({super.key, required this.statName, required this.value});

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0, 255);
    final progress = clamped / 255.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              PokemonLabels.stat(statName),
              style: const TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$clamped',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Spline Sans Mono',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF172554),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
