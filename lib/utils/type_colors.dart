import 'package:flutter/material.dart';

/// Warna penanda filter, latar Detail, dan chip untuk setiap tipe Pokémon.
class PokemonTypePalette {
  const PokemonTypePalette({
    required this.dot,
    required this.bannerBackground,
    required this.chipBackground,
    required this.chipForeground,
  });

  final Color dot;
  final Color bannerBackground;
  final Color chipBackground;
  final Color chipForeground;
}

const PokemonTypePalette _defaultPalette = PokemonTypePalette(
  dot: Color(0xFFA8A878),
  bannerBackground: Color(0xFFF1F5F9),
  chipBackground: Color(0xFF475569),
  chipForeground: Colors.white,
);

const Map<String, PokemonTypePalette> _typePalettes = {
  'normal': PokemonTypePalette(
    dot: Color(0xFFA8A878),
    bannerBackground: Color(0xFFF3F4EC),
    chipBackground: Color(0xFFA8A77A),
    chipForeground: Color(0xFF0F172A),
  ),
  'fire': PokemonTypePalette(
    dot: Color(0xFFF08030),
    bannerBackground: Color(0xFFFFEDD5),
    chipBackground: Color(0xFFC2410C),
    chipForeground: Colors.white,
  ),
  'water': PokemonTypePalette(
    dot: Color(0xFF6890F0),
    bannerBackground: Color(0xFFDBEAFE),
    chipBackground: Color(0xFF1D4ED8),
    chipForeground: Colors.white,
  ),
  'grass': PokemonTypePalette(
    dot: Color(0xFF78C850),
    bannerBackground: Color(0xFFDCFCE7),
    chipBackground: Color(0xFF15803D),
    chipForeground: Colors.white,
  ),
  'electric': PokemonTypePalette(
    dot: Color(0xFFF8D030),
    bannerBackground: Color(0xFFFEF3C7),
    chipBackground: Color(0xFFFACC15),
    chipForeground: Color(0xFF0F172A),
  ),
  'ice': PokemonTypePalette(
    dot: Color(0xFF98D8D8),
    bannerBackground: Color(0xFFE0F2FE),
    chipBackground: Color(0xFF7DD3FC),
    chipForeground: Color(0xFF0F172A),
  ),
  'fighting': PokemonTypePalette(
    dot: Color(0xFFC03028),
    bannerBackground: Color(0xFFFEE2E2),
    chipBackground: Color(0xFFB91C1C),
    chipForeground: Colors.white,
  ),
  'poison': PokemonTypePalette(
    dot: Color(0xFFA040A0),
    bannerBackground: Color(0xFFF3E8FF),
    chipBackground: Color(0xFF7E22CE),
    chipForeground: Colors.white,
  ),
  'ground': PokemonTypePalette(
    dot: Color(0xFFE0C068),
    bannerBackground: Color(0xFFFEF3C7),
    chipBackground: Color(0xFFD97706),
    chipForeground: Color(0xFF0F172A),
  ),
  'flying': PokemonTypePalette(
    dot: Color(0xFFA890F0),
    bannerBackground: Color(0xFFEDE9FE),
    chipBackground: Color(0xFF6D28D9),
    chipForeground: Colors.white,
  ),
  'psychic': PokemonTypePalette(
    dot: Color(0xFFF85888),
    bannerBackground: Color(0xFFFCE7F3),
    chipBackground: Color(0xFFBE185D),
    chipForeground: Colors.white,
  ),
  'bug': PokemonTypePalette(
    dot: Color(0xFFA8B820),
    bannerBackground: Color(0xFFECFCCB),
    chipBackground: Color(0xFF4D7C0F),
    chipForeground: Colors.white,
  ),
  'rock': PokemonTypePalette(
    dot: Color(0xFFB8A038),
    bannerBackground: Color(0xFFF5F5F4),
    chipBackground: Color(0xFF78716C),
    chipForeground: Colors.white,
  ),
  'ghost': PokemonTypePalette(
    dot: Color(0xFF705898),
    bannerBackground: Color(0xFFEDE9FE),
    chipBackground: Color(0xFF5B21B6),
    chipForeground: Colors.white,
  ),
  'dragon': PokemonTypePalette(
    dot: Color(0xFF7038F8),
    bannerBackground: Color(0xFFE0E7FF),
    chipBackground: Color(0xFF4338CA),
    chipForeground: Colors.white,
  ),
  'dark': PokemonTypePalette(
    dot: Color(0xFF705848),
    bannerBackground: Color(0xFFE7E5E4),
    chipBackground: Color(0xFF44403C),
    chipForeground: Colors.white,
  ),
  'steel': PokemonTypePalette(
    dot: Color(0xFFB8B8D0),
    bannerBackground: Color(0xFFE2E8F0),
    chipBackground: Color(0xFF475569),
    chipForeground: Colors.white,
  ),
  'fairy': PokemonTypePalette(
    dot: Color(0xFFEE99AC),
    bannerBackground: Color(0xFFFCE7F3),
    chipBackground: Color(0xFFF9A8D4),
    chipForeground: Color(0xFF0F172A),
  ),
};

PokemonTypePalette paletteForType(String? typeSlug) {
  if (typeSlug == null) return _defaultPalette;
  return _typePalettes[typeSlug.toLowerCase()] ?? _defaultPalette;
}

class TypeColors {
  static Color of(String type) => paletteForType(type).dot;

  static Color labelOf(String type) => paletteForType(type).chipForeground;
}
