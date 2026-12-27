# Konteks proyek

MonDex adalah aplikasi Flutter untuk tugas Pemrograman Aplikasi Bergerak Kelompok 2. Tim mengumpulkan tautan repositori publik dan video YouTube *unlisted* melalui Google Classroom. Target pengumpulan 29 Desember 2026, tenggat 30 Desember 2026.

## Keputusan teknis

- Gunakan Flutter stable dan Dart sesuai [versi CI](../.github/workflows/flutter-ci.yml). Sepakati perubahan SDK bersama tim.
- Pertahankan ID Android `com.kelompok2.flutter_app` dan kunci penandatanganan untuk pembaruan APK. Nama paket Dart adalah `flutter_app`.
- Gunakan `provider` untuk data bersama dan `setState` untuk interaksi lokal. Tim perlu bisa menjelaskan alur ini saat demo.
- Simpan koleksi di HP. Aplikasi mengakses PokeAPI langsung tanpa server tim.

## Alur data

| Bagian | Tanggung jawab |
| --- | --- |
| [main.dart](../lib/main.dart) | Menyediakan layanan dan koleksi bersama, mengatur empat tab serta navigasi ke Detail. |
| [PokeApiService](../lib/services/poke_api_service.dart) | Mengambil JSON melalui `http`, menyimpan respons di memori, dan menerjemahkan kegagalan jaringan. |
| [Model](../lib/models/) | Mengubah JSON menjadi data daftar, detail, spesies, dan tahap evolusi. |
| [CollectionProvider](../lib/providers/collection_provider.dart) | Menyimpan Dimiliki dan Favorit lewat `shared_preferences`. Tab Semua menggabungkan keduanya berdasarkan ID. |
| [Layar](../lib/screens/) | Menampilkan data, menerima gestur, dan memperbarui tampilan ketika koleksi berubah. |

Contoh alur F6 — pengguna menandai Pikachu sebagai Favorit di Detail. `CollectionProvider` menyimpan pilihan dan memberi tahu Beranda serta Koleksi. Progres Dimiliki tetap sama sampai pengguna menambahkan Pikachu ke Koleksi.

## Perangkat pengembangan

Gunakan Flutter bersama Android SDK dan JDK 17. Periksa versi Dart lewat `flutter --version`. Gunakan `cached_network_image` untuk gambar dan `audioplayers` untuk suara. Koleksi menggunakan `shared_preferences`, sedangkan `TeamProvider` menyimpan data tim versi lama.

## Acuan tim

Gunakan [PRD](PRD.md) untuk cakupan, [API](API.md) untuk kontrak data, dan [panduan kontribusi](../CONTRIBUTING.md) untuk pembagian file. Perbarui keputusan teknis di sini saat tim menyepakati perubahan.

Pantau pekerjaan di [Issues](https://github.com/Ediputra07/pab-kelompok2/issues). Catat hasil uji perangkat di [QA](QA.md) dan gunakan [naskah demo](DEMO.md) untuk rekaman.
