# Integrasi PokeAPI

[PokeApiService](../lib/services/poke_api_service.dart) mengirim permintaan GET ke `https://pokeapi.co/api/v2` tanpa kunci API. [ApiConstants](../lib/utils/constants.dart) menentukan alamat dasar, batas waktu 15 detik, dan ukuran halaman 20 spesies. [Referensi PokeAPI v2](https://pokeapi.co/docs/v2)

## Permintaan

| Metode | Endpoint | Hasil |
| --- | --- | --- |
| `fetchPage` | `/pokemon-species?offset={offset}&limit=20` | Daftar ringkas dan jumlah spesies dari `count` |
| `fetchSpeciesCount` | `/pokemon-species?limit=1` | Total spesies saat aplikasi belum menyimpan `count` |
| `fetchAllSpecies` | `/pokemon-species?limit={count}` | Indeks nama dan nomor untuk pencarian, filter, dan kuis |
| `fetchByType` | `/type/{type}` | Daftar berdasarkan nama tipe API, misalnya `fire` |
| `fetchMatchup` | `/type/{type}` | Pengali serangan yang diterima dari `damage_relations` untuk setiap tipe target. |
| `fetchDetail` | `/pokemon/{id}` | Ukuran, kemampuan, tipe, statistik, gambar, dan suara |
| `fetchSpecies` | `/pokemon-species/{id}` | Deskripsi, kategori, dan tautan evolusi |
| `fetchEvolution` | `/evolution-chain/{id}` | Rantai evolusi dari ID pada `evolution_chain.url` |

## Dari daftar ke detail

1. Daftar memakai satu entri per spesies. `idFromUrl` membaca nomor dari `results[].url`. `ApiConstants.artworkUrl(id)` menghasilkan URL gambar tanpa permintaan detail per kartu.
2. Pencarian mencocokkan bagian nama atau awalan nomor. `#025` dan `25` dapat menampilkan Pikachu serta nomor lain yang diawali 25. Layar daftar menunggu 450 milidetik setelah ketikan terakhir, lalu menggabungkan hasil dengan tipe, rentang nomor generasi, dan urutan yang dipilih.
3. Untuk Pikachu, `/pokemon/25` memberikan `height = 4` desimeter dan `weight = 60` hektogram. Model menampilkan 0,4 m dan 6 kg. Suara memakai `cries.latest` dengan cadangan `cries.legacy`.
4. `/pokemon-species/25` menyediakan deskripsi bahasa Inggris dan tautan evolusi. `EvolutionStage.fromChainJson` menelusuri `chain.evolves_to` dan mempertahankan tahap yang sama untuk cabang setingkat.

## Cache dan kegagalan

Layanan menyimpan maksimal 40 respons JSON per instans. Saat cache penuh, respons yang paling lama tidak diakses dikeluarkan. Indeks spesies, jumlah spesies, dan tipe utama disimpan terpisah.

Tarik daftar ke bawah untuk memuat ulang halaman awal atau hasil pencarian dan filter yang aktif. Aplikasi membuang cache halaman daftar, indeks, jumlah spesies, dan tipe yang dipilih. Detail Pokémon tetap tersimpan. Jika jaringan gagal, hasil yang sedang dilihat tetap tampil. Koleksi disimpan di perangkat dan bisa dibuka saat luring.

| Kondisi | Penanganan |
| --- | --- |
| Koneksi terputus atau waktu habis | Tampilkan pesan jaringan dan tombol coba lagi. |
| HTTP 404 | Beri tahu pengguna bahwa data Pokémon tidak ditemukan. |
| HTTP 429 | Minta pengguna menunggu sebelum mencoba lagi. |
| Status HTTP lain selain 200 | Tampilkan kode kesalahan melalui `PokeApiException`. |
| Jumlah spesies tidak valid | Hapus respons hitungan dari cache dan pertahankan koleksi lokal. |

## Verifikasi

```bash
flutter test test/poke_api_test.dart
curl -fsS 'https://pokeapi.co/api/v2/pokemon-species?limit=2'
```

Periksa bahwa `results` memuat Bulbasaur dan Ivysaur serta `count` bernilai positif.
