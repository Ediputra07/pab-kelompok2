/// Rentang nomor Pokédex untuk setiap generasi (Gen I – Gen IX).
enum PokemonGeneration {
  gen1(label: 'Gen I · Kanto', startId: 1, endId: 151),
  gen2(label: 'Gen II · Johto', startId: 152, endId: 251),
  gen3(label: 'Gen III · Hoenn', startId: 252, endId: 386),
  gen4(label: 'Gen IV · Sinnoh', startId: 387, endId: 493),
  gen5(label: 'Gen V · Unova', startId: 494, endId: 649),
  gen6(label: 'Gen VI · Kalos', startId: 650, endId: 721),
  gen7(label: 'Gen VII · Alola', startId: 722, endId: 809),
  gen8(label: 'Gen VIII · Galar', startId: 810, endId: 905),
  gen9(label: 'Gen IX · Paldea', startId: 906, endId: 1025);

  const PokemonGeneration({
    required this.label,
    required this.startId,
    required this.endId,
  });

  final String label;
  final int startId;
  final int endId;

  /// Mengembalikan `true` jika nomor Pokédex [id] masuk dalam generasi ini.
  bool contains(int id) => id >= startId && id <= endId;
}

/// Pilihan urutan daftar Pokémon yang didukung pada layar list.
enum PokemonSortOption {
  numberAsc(label: 'Nomor Menaik (#0001 – #1025)', shortLabel: 'Nomor Menaik'),
  numberDesc(
    label: 'Nomor Menurun (#1025 – #0001)',
    shortLabel: 'Nomor Menurun',
  ),
  nameAsc(label: 'Nama A–Z', shortLabel: 'Nama A–Z');

  const PokemonSortOption({required this.label, required this.shortLabel});

  final String label;
  final String shortLabel;
}
