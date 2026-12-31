import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/evolution_stage.dart';
import '../models/type_matchup.dart';
import '../models/pokemon_detail.dart';
import '../models/pokemon_species.dart';
import '../models/pokemon_summary.dart';
import '../utils/constants.dart';
import '../utils/id_from_url.dart';

/// Error yang pesannya siap ditampilkan ke pengguna.
class PokeApiException implements Exception {
  const PokeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Satu-satunya tempat aplikasi memanggil PokeAPI.
///
/// Simpan tipe utama secara terpisah agar kartu tetap ringan saat menggulir.
class PokeApiService {
  PokeApiService({http.Client? client}) : _client = client ?? http.Client();

  static final PokeApiService shared = PokeApiService();
  final Map<int, String> _primaryTypeCache = {};

  String? cachedPrimaryType(int id) => _primaryTypeCache[id];

  final http.Client _client;
  // Batasi respons mentah yang besar. Peta Dart mempertahankan urutan penyisipan.
  static const _maxResponses = 40;
  final Map<String, dynamic> _cache = {};
  final Map<String, Future<dynamic>> _pending = {};
  List<PokemonSummary>? _allSpecies;
  int? _speciesCount;

  /// Buang halaman dan indeks daftar saat pengguna menarik untuk menyegarkan.
  /// Pertahankan detail, gambar, dan tipe lain yang tidak sedang difilter.
  void invalidateListCache(Iterable<String> types) {
    _allSpecies = null;
    _speciesCount = null;
    _cache.removeWhere(
      (url, _) => url.startsWith('${ApiConstants.baseUrl}/pokemon-species?'),
    );
    for (final type in types) {
      _cache.remove('${ApiConstants.baseUrl}/type/$type');
    }
  }

  /// Satu halaman untuk layar list (urut nomor Pokédex, tanpa varian/form).
  Future<List<PokemonSummary>> fetchPage({
    int offset = 0,
    int limit = ApiConstants.pageSize,
  }) async {
    final json = await _getJson(
      '${ApiConstants.baseUrl}/pokemon-species?offset=$offset&limit=$limit',
    ) as Map<String, dynamic>;
    final count = json['count'];
    if (count is int && count > 0) _speciesCount = count;
    return _summaries(json['results'] as List<dynamic>);
  }

  /// Satu permintaan ringan untuk progres Koleksi, tanpa mengunduh semua nama.
  Future<int> fetchSpeciesCount() async {
    final cached = _speciesCount;
    if (cached != null) return cached;

    const url = '${ApiConstants.baseUrl}/pokemon-species?limit=1';
    final page = await _getJson(url) as Map<String, dynamic>;
    final count = page['count'];
    if (count is! int || count <= 0) {
      _cache.remove(url);
      throw const PokeApiException('Total spesies belum tersedia.');
    }
    _speciesCount = count;
    return count;
  }

  /// Semua spesies (sekitar 1.000+), diambil sekali lalu disimpan.
  /// Dipakai untuk pencarian, karena PokeAPI tidak punya pencarian sebagian nama.
  Future<List<PokemonSummary>> fetchAllSpecies() async {
    final cached = _allSpecies;
    if (cached != null) return cached;

    final count = await fetchSpeciesCount();

    final json = await _getJson(
      '${ApiConstants.baseUrl}/pokemon-species?limit=$count',
    ) as Map<String, dynamic>;
    final all = _summaries(json['results'] as List<dynamic>)
      ..sort((a, b) => a.id.compareTo(b.id));
    return _allSpecies = all;
  }

  /// Cari berdasarkan sebagian nama (`pika`) atau nomor (`25`, `#025`).
  Future<List<PokemonSummary>> search(String query) async {
    final q = query.trim().toLowerCase().replaceFirst('#', '');
    if (q.isEmpty) return const [];

    final all = await fetchAllSpecies();
    final number = int.tryParse(q);
    if (number != null) {
      return all
          .where((p) => p.id.toString().startsWith(number.toString()))
          .toList();
    }
    return all.where((p) => p.name.contains(q)).toList();
  }

  /// Daftar Pokémon dengan tipe tertentu, misalnya `fire`.
  Future<List<PokemonSummary>> fetchByType(String type) async {
    final all = await fetchAllSpecies();
    final maxId = all.isEmpty ? 0 : all.last.id;

    final json = await _getJson(
      '${ApiConstants.baseUrl}/type/$type',
    ) as Map<String, dynamic>;
    final result =
        (json['pokemon'] as List<dynamic>)
            .map((entry) {
              final summary = PokemonSummary.fromJson(
                entry['pokemon'] as Map<String, dynamic>,
              );
              // Tipe terpilih bisa merupakan tipe kedua. Hanya slot 1 yang utama.
              if (entry['slot'] == 1) _primaryTypeCache[summary.id] = type;
              return PokemonSummary(
                id: summary.id,
                name: summary.name,
                primaryType: _primaryTypeCache[summary.id],
              );
            })
            // Buang varian/form (id di atas 10000) agar sama dengan list utama.
            .where((p) => p.id > 0 && p.id <= maxId)
            .toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    return result;
  }

  Future<List<PokemonSummary>> fetchByTypes(List<String> types) async {
    if (types.isEmpty) return fetchAllSpecies();
    final lists = await Future.wait(types.map(fetchByType));
    if (lists.length == 1) return lists.first;
    final ids = lists.last.map((item) => item.id).toSet();
    return [
      for (final item in lists.first)
        if (ids.contains(item.id))
          PokemonSummary(
            id: item.id,
            name: item.name,
            primaryType: _primaryTypeCache[item.id],
          ),
    ];
  }

  /// Relasi defensif modern. Gunakan cache yang juga dipakai filter tipe.
  Future<TypeMatchup> fetchMatchup(List<String> types) async {
    if (types.isEmpty) {
      throw const PokeApiException('Tipe tidak tersedia.');
    }
    final entries = await Future.wait(
      types.toSet().map((type) async {
        final data = await _getJson('${ApiConstants.baseUrl}/type/$type');
        return data as Map<String, dynamic>;
      }),
    );
    return TypeMatchup.fromTypes(entries);
  }

  /// Mengambil tipe utama Pokémon untuk pewarnaan latar kartu.
  Future<String?> fetchPrimaryType(int id) async {
    final cached = _primaryTypeCache[id];
    if (cached != null) return cached;

    final detail = await fetchDetail(id);
    if (detail.types.isEmpty) return null;
    return _primaryTypeCache[id] = detail.types.first;
  }

  Future<PokemonDetail> fetchDetail(int id) async {
    final json = await _getJson('${ApiConstants.baseUrl}/pokemon/$id');
    final detail = PokemonDetail.fromJson(json as Map<String, dynamic>);
    if (detail.types.isNotEmpty) {
      _primaryTypeCache[id] = detail.types.first;
    }
    return detail;
  }

  Future<PokemonSpecies> fetchSpecies(int id) async {
    final json = await _getJson('${ApiConstants.baseUrl}/pokemon-species/$id');
    return PokemonSpecies.fromJson(json as Map<String, dynamic>);
  }

  /// [url] diambil dari `PokemonSpecies.evolutionChainUrl`.
  Future<List<EvolutionStage>> fetchEvolution(String url) async {
    final id = idFromUrl(url);
    final json = await _getJson('${ApiConstants.baseUrl}/evolution-chain/$id');
    return EvolutionStage.fromChainJson(json as Map<String, dynamic>);
  }

  void dispose() => _client.close();

  List<PokemonSummary> _summaries(List<dynamic> results) => results
      .map((e) => PokemonSummary.fromJson(e as Map<String, dynamic>))
      .toList();

  Future<dynamic> _getJson(String url) async {
    if (_cache.containsKey(url)) {
      final value = _cache.remove(url);
      _cache[url] = value;
      return value;
    }
    final running = _pending[url];
    if (running != null) return running;
    final request = _downloadJson(url);
    _pending[url] = request;
    try {
      return await request;
    } finally {
      _pending.remove(url);
    }
  }

  Future<dynamic> _downloadJson(String url) async {
    final http.Response response;
    try {
      response = await _client
          .get(Uri.parse(url))
          .timeout(ApiConstants.timeout);
    } on SocketException {
      throw const PokeApiException(
        'Tidak ada koneksi internet. Periksa jaringanmu lalu coba lagi.',
      );
    } on TimeoutException {
      throw const PokeApiException('Server terlalu lama merespons. Coba lagi.');
    } on http.ClientException {
      throw const PokeApiException('Gagal terhubung ke server. Coba lagi.');
    }

    if (response.statusCode == 404) {
      throw const PokeApiException('Data Pokémon tidak ditemukan.');
    }
    if (response.statusCode == 429) {
      throw const PokeApiException(
        'Terlalu banyak permintaan. Tunggu sebentar.',
      );
    }
    if (response.statusCode != 200) {
      throw PokeApiException(
        'Server error (${response.statusCode}). Coba lagi.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (_cache.length >= _maxResponses) _cache.remove(_cache.keys.first);
    _cache[url] = decoded;
    return decoded;
  }
}
