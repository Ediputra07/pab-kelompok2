import 'package:flutter/material.dart';

import '../utils/pokemon_labels.dart';
import '../utils/type_colors.dart';

class TypeChip extends StatelessWidget {
  final String type;

  const TypeChip({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final bgColor = TypeColors.of(type);
    final textColor = TypeColors.labelOf(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: ShapeDecoration(color: bgColor, shape: const StadiumBorder()),
      child: Text(
        PokemonLabels.type(type),
        style: TextStyle(
          fontFamily: 'Instrument Sans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
