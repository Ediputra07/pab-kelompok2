import 'package:flutter/material.dart';

import '../app_language.dart';

import '../utils/pokemon_labels.dart';
import '../utils/type_colors.dart';

class TypeChip extends StatelessWidget {
  final String type;

  const TypeChip({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final bgColor = paletteForType(type).chipBackground;
    final textColor = TypeColors.labelOf(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: ShapeDecoration(color: bgColor, shape: const StadiumBorder()),
      child: Text(
        context.label(PokemonLabels.type(type)),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(fontWeight: FontWeight.w700, color: textColor),
      ),
    );
  }
}
