# Catatan API — PokeAPI

Dokumentasi resmi: https://pokeapi.co/docs/v2

- Base URL: `https://pokeapi.co/api/v2`
- Tanpa API key, hanya metode GET.
- **Fair use:** PokeAPI meminta respons disimpan (cache) dan frekuensi request dibatasi. IP yang menyalahgunakan bisa diblokir permanen. Karena itu semua panggilan API wajib lewat `PokeApiService`, yang menyimpan setiap respons di memori.

Semua URL hanya boleh ada di `lib/services/poke_api_service.dart` dan `lib/utils/constants.dart`.

## Endpoint yang dipakai

| Kebutuhan | Endpoint | Method di service |
|---|---|---|
| List per halaman | `/pokemon-species?offset={o}&limit=20` | `fetchPage(offset:)` |
| Semua nama (untuk pencarian) | `/pokemon-species?limit={count}` | `fetchAllSpecies()`, `search(query)` |
| Filter tipe | `/type/{nama}` | `fetchByType(type)` |
| Detail | `/pokemon/{id}` | `fetchDetail(id)` |
| Deskripsi & info evolusi | `/pokemon-species/{id}` | `fetchSpecies(id)` |
| Rantai evolusi | `/evolution-chain/{id}` | `fetchEvolution(url)` |

### Kenapa list memakai `/pokemon-species`, bukan `/pokemon`

`/pokemon` juga berisi varian/form (Mega, Alola, dan lainnya) dengan id di atas 10000. `/pokemon-species` hanya berisi satu entri per spesies, urut nomor Pokédex, sehingga cocok untuk list utama. Id spesies sama dengan id bentuk standarnya di `/pokemon/{id}`.

### Pencarian

PokeAPI tidak mendukung pencarian sebagian nama (`/pokemon/pika` menghasilkan 404). Solusinya: ambil semua nama spesies sekali (sekitar 1.000 item, kecil), simpan, lalu saring di aplikasi. Jumlah spesies diambil dinamis dari field `count`, bukan ditulis tetap.

## Format respons

### List (`/pokemon-species?limit=2`)

```json
{
  "count": 1025,
  "next": "https://pokeapi.co/api/v2/pokemon-species?offset=2&limit=2",
  "previous": null,
  "results": [
    { "name": "bulbasaur", "url": "https://pokeapi.co/api/v2/pokemon-species/1/" },
    { "name": "ivysaur", "url": "https://pokeapi.co/api/v2/pokemon-species/2/" }
  ]
}
```

Id diambil dari ujung URL (`idFromUrl`). Gambar list dibentuk langsung dari id (`ApiConstants.artworkUrl(id)`), jadi layar list tidak perlu memanggil detail per item.

### Detail (`/pokemon/25`, field yang dipakai)

| Field | Isi | Catatan |
|---|---|---|
| `id`, `name` | 25, `pikachu` | Nama ditampilkan lewat `PokemonLabels.formatName` |
| `height` | 4 | Desimeter → `heightM` = 0,4 m |
| `weight` | 60 | Hektogram → `weightKg` = 6,0 kg |
| `types[].type.name` | `electric` | Diurutkan per `slot`, label lewat `PokemonLabels.type` |
| `stats[].base_stat`, `stats[].stat.name` | 35, `hp` | Label lewat `PokemonLabels.stat` |
| `abilities[].ability.name`, `is_hidden` | `static`, false | |
| `sprites.other["official-artwork"].front_default` | URL .png | Cadangan: `artworkUrl(id)` |
| `cries.latest` / `cries.legacy` | URL .ogg | Bisa null; tombol suara disembunyikan jika null |

### Spesies (`/pokemon-species/25`, field yang dipakai)

| Field | Isi |
|---|---|
| `flavor_text_entries` (bahasa `en`) | Deskripsi; karakter `\n` dan `\f` dibersihkan |
| `genera` (bahasa `en`) | Kategori, misalnya "Mouse Pokémon" |
| `evolution_chain.url` | URL rantai evolusi |
| `is_legendary`, `is_mythical`, `habitat`, `generation` | Info tambahan |

### Evolusi (`/evolution-chain/10`)

Bentuknya pohon: `chain.species` lalu `chain.evolves_to[]` yang bersarang. `EvolutionStage.fromChainJson` meratakannya menjadi list berurutan dengan nomor tahap (`stage`), syarat level (`minLevel`), pemicu (`trigger`), dan item. Cabang seperti Eevee tetap masuk dengan nomor tahap yang sama.

## Penanganan error

| Kondisi | Pesan ke pengguna (`PokeApiException.message`) |
|---|---|
| Tidak ada internet | Tidak ada koneksi internet. Periksa jaringanmu lalu coba lagi. |
| Timeout 15 detik | Server terlalu lama merespons. Coba lagi. |
| 404 | Data Pokémon tidak ditemukan. |
| 429 | Terlalu banyak permintaan. Tunggu sebentar. |
| Status lain | Server error (kode). Coba lagi. |

## Tes cepat dari terminal

```bash
curl -s "https://pokeapi.co/api/v2/pokemon-species?limit=2"
curl -s "https://pokeapi.co/api/v2/pokemon/25" | head -c 500
curl -s "https://pokeapi.co/api/v2/evolution-chain/10" | head -c 500
```
