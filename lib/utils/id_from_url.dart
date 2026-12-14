/// Mengambil id angka dari URL resource PokeAPI.
///
/// Contoh: `https://pokeapi.co/api/v2/pokemon-species/25/` menjadi `25`.
/// Mengembalikan 0 jika tidak ada angka di akhir URL.
int idFromUrl(String url) {
  final match = RegExp(r'/(\d+)/?$').firstMatch(url);
  return match == null ? 0 : int.parse(match.group(1)!);
}
