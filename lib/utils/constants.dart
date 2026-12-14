/// Konstanta bersama untuk akses PokeAPI.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://pokeapi.co/api/v2';

  /// Jumlah item per halaman di layar list.
  static const int pageSize = 20;

  /// Batas waktu setiap request.
  static const Duration timeout = Duration(seconds: 15);

  /// Gambar resmi (official artwork) bisa dibentuk langsung dari id,
  /// jadi layar list tidak perlu memanggil endpoint detail per item.
  static String artworkUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/'
      'pokemon/other/official-artwork/$id.png';
}
