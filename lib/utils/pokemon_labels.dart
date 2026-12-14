/// Label berbahasa Indonesia untuk data PokeAPI (yang aslinya berbahasa Inggris).
class PokemonLabels {
  PokemonLabels._();

  static const Map<String, String> types = {
    'normal': 'Normal',
    'fire': 'Api',
    'water': 'Air',
    'grass': 'Rumput',
    'electric': 'Listrik',
    'ice': 'Es',
    'fighting': 'Petarung',
    'poison': 'Racun',
    'ground': 'Tanah',
    'flying': 'Terbang',
    'psychic': 'Psikis',
    'bug': 'Serangga',
    'rock': 'Batu',
    'ghost': 'Hantu',
    'dragon': 'Naga',
    'dark': 'Gelap',
    'steel': 'Baja',
    'fairy': 'Peri',
  };

  static const Map<String, String> stats = {
    'hp': 'HP',
    'attack': 'Serangan',
    'defense': 'Pertahanan',
    'special-attack': 'Serangan Khusus',
    'special-defense': 'Pertahanan Khusus',
    'speed': 'Kecepatan',
  };

  static String type(String name) => types[name] ?? formatName(name);

  static String stat(String name) => stats[name] ?? formatName(name);

  /// `mr-mime` menjadi `Mr Mime`, `pikachu` menjadi `Pikachu`.
  static String formatName(String name) => name
      .split('-')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');

  /// Nomor Pokédex dengan tiga digit, misalnya `#025`.
  static String number(int id) => '#${id.toString().padLeft(3, '0')}';
}
