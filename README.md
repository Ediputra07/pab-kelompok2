# MonDex

[**Unduh APK Android · beta 1**](https://github.com/Ediputra07/pab-kelompok2/releases/download/v1.0.0-beta.1/MonDex-v1.0.0-beta.1.apk) · [Semua rilis dan SHA-256](https://github.com/Ediputra07/pab-kelompok2/releases) · [Status pengujian](docs/QA.md)

Ensiklopedia Pokémon berbahasa Indonesia untuk Android. Dibuat dengan Flutter, data dari [PokeAPI](https://pokeapi.co).

Tugas akhir mata kuliah Pemrograman Aplikasi Bergerak, Kelompok 2, Sistem Informasi, Fakultas Teknik, Universitas Trunojoyo Madura.

## Tampilan aplikasi

| Beranda | Mondéx | Detail | Koleksi Saya |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/beranda.png" width="220" alt="Beranda dengan jumlah Pokémon dimiliki, favorit, dan rekomendasi"> | <img src="docs/screenshots/daftar.png" width="220" alt="Pencarian, filter tipe, dan kartu spesies menurut nomor"> | <img src="docs/screenshots/detail.png" width="220" alt="Detail Pikachu dengan tipe Listrik, tombol suara, dan statistik"> | <img src="docs/screenshots/koleksi.png" width="220" alt="Progres dan grid Koleksi dengan pilihan Semua, Favorit, dan Dimiliki"> |

Tangkapan layar dari widget Flutter pada ukuran 412 × 912, dengan data dan gambar dari PokeAPI serta contoh koleksi lokal. [Panduan demo](docs/DEMO.md) · [Checklist uji dua HP](docs/QA.md)

## Fitur

- **Navigasi 4 tab**: Beranda, Mondéx, Koleksi, dan Kuis.
- **Daftar Pokémon (Mondéx)**: semua spesies, urut nomor, dimuat bertahap saat di-scroll.
- **Pencarian**: berdasarkan sebagian nama (`pika`) atau nomor (`25`, `#025`).
- **Filter tipe**: tampilkan Pokémon dengan tipe tertentu, misalnya Api atau Air.
- **Detail**: tipe, tinggi, berat, kemampuan, statistik dasar, dan rantai evolusi.
- **Suara Pokémon**: putar suara khas tiap Pokémon dari layar detail.
- **Koleksi Saya**: simpan Pokémon di HP. Lihat tab Semua, Favorit, dan Dimiliki. Progres menghitung jumlah spesies yang dimiliki. Data lokal tetap bisa dibuka dalam mode pesawat.
- **Beranda**: pintasan pencarian, jumlah Pokémon dimiliki dan favorit, daftar favorit, dan rekomendasi.
- **Kuis Tebak Siluet**: jawab 10 soal dengan empat pilihan per soal, lalu lihat skor dan akurasi.
- **Gestur kartu**: ketuk untuk membuka Detail, ketuk dua kali untuk mengubah Favorit, atau tekan lama untuk mengubah Dimiliki.
- **Bahasa Indonesia**: label, nama tipe, nama stats, dan pesan error.

## Teknologi

| Bagian | Yang dipakai |
|---|---|
| Framework | Flutter 3.47.8, Dart 3.13.7 |
| Data | PokeAPI v2 (tanpa API key) |
| HTTP | `http` |
| State | `provider` |
| Penyimpanan lokal | `shared_preferences` |
| Gambar | `cached_network_image` |
| Audio | `audioplayers` |
| CI/CD | GitHub Actions (analyze, test, build APK) |

## Menjalankan Aplikasi

Prasyarat: Flutter 3.47.8 dan Android SDK (lewat Android Studio). Cek dengan `flutter doctor`.

```bash
git clone https://github.com/Ediputra07/pab-kelompok2.git
cd pab-kelompok2
flutter pub get
flutter run
```

Untuk HP Android, aktifkan **Developer options → USB debugging**, sambungkan kabel data, lalu izinkan akses di HP. Pastikan HP terdeteksi dengan `flutter devices`. Build pertama butuh 5–10 menit karena mengunduh NDK dan Build-Tools.

Menjalankan tes:

```bash
flutter test
```

## Rilis Android

Push ke `main` menghasilkan APK uji di Actions. GitHub Releases hanya diperbarui saat tag versi dikirim. Beta pertama dipakai untuk pengujian sebelum rilis stabil.

Untuk instalasi dan pembaruan, unduh APK bertanda tangan dari [GitHub Releases](https://github.com/Ediputra07/pab-kelompok2/releases). Buka berkas APK di Android dan konfirmasi pemasangan. Pakai versi dengan nomor build lebih tinggi agar aplikasi bisa diperbarui tanpa menghapus data Koleksi.

APK dari **Actions** memakai kunci debug. Jika Android menolak pembaruan dari APK uji lama karena tanda tangan berbeda, simpan dulu catatan Koleksi. Uninstall akan menghapus data lokal.

### Menerbitkan versi berikutnya

1. Naikkan versi dan nomor build di `pubspec.yaml` melalui PR. Contoh dari `1.0.0-beta.2+3` menjadi `1.0.0-beta.3+4`.
2. Sesudah PR masuk ke `main`, jalankan perintah berikut dari working tree yang bersih. Pastikan versi commit yang akan diberi tag sesuai.

   ```bash
   git fetch origin main
   git show origin/main:pubspec.yaml | grep '^version:'
   git tag -a v1.0.0-beta.3 origin/main -m "MonDex v1.0.0-beta.3"
   git push origin refs/tags/v1.0.0-beta.3
   ```

3. [Android Release](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/android-release.yml) memeriksa versi, memanggil Flutter CI untuk analisis, tes, dan build APK. Job rilis menandatangani ulang APK, memeriksa sertifikat, versi, label dan izin internet, lalu mengunggah APK dan SHA-256. Tag beta, alpha, atau rc menghasilkan pre-release. Untuk versi stabil gunakan pola `v1.0.0` dan naikkan nomor build lagi.
4. Di GitHub, periksa APK dan checksum dari tag yang sama. Simpan ID aplikasi dan sertifikat rilis agar Android mengenali pembaruan. Jika job gagal, periksa log sebelum mencoba ulang. Jangan memindahkan tag yang sudah diterbitkan.

Environment `android-release` hanya dapat dipakai tag `v*` dan berisi secret `ANDROID_KEYSTORE_BASE64` dan `ANDROID_KEYSTORE_PASSWORD` serta variabel sidik jari `ANDROID_CERT_SHA256`. Alias kunci adalah `mondex`. Simpan cadangan kunci dan kata sandi di luar repo.

## Mengunduh APK uji dari Actions

1. Buka [GitHub Actions](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/flutter-ci.yml) dan pilih **Flutter CI** yang lulus di branch **main**. Periksa SHA commit bila tim menguji versi tertentu.
2. Masuk ke GitHub, unduh artefak `apk-<SHA>`, lalu ekstrak file ZIP.
3. Pasang `app-release.apk` di HP Android. Aktifkan internet untuk memuat data baru, gambar, dan suara. Simpan APK yang sama untuk kedua penguji.

Artefak CI tersedia selama 14 hari. Catat hasil pengujian di [docs/QA.md](docs/QA.md).

## Struktur Proyek

```
lib/
├── main.dart
├── models/      bentuk data dari PokeAPI
├── services/    pemanggilan API dan cache
├── providers/   state bersama (Koleksi Saya)
├── screens/     satu file per layar (detail/ punya subfolder)
├── widgets/     komponen yang dipakai ulang
└── utils/       konstanta dan label bahasa Indonesia
test/            unit test dan widget test
docs/            PRD, catatan API, konteks proyek
```

## Dokumentasi

- [PRD](docs/PRD.md): tujuan, fitur, dan kriteria selesai.
- [Catatan API](docs/API.md): endpoint dan field PokeAPI yang dipakai.
- [Panduan Kontribusi](CONTRIBUTING.md): alur Git, format commit, kepemilikan file, dan solusi masalah umum.
- [AGENTS.md](AGENTS.md) dan [CLAUDE.md](CLAUDE.md): aturan untuk AI coding agent.

## Tim

| Nama | NIM | Peran |
|---|---|---|
| Edi Putra | 240441100011 | Tech Lead & Data |
| Dhani Kusuma Prasetyo | 240441100079 | UI/UX Designer-Dev (tema, komponen, Quiz) |
| Mohammad Yoga Saputra | 240441100090 | Feature Developer (navigasi, detail, suara) |
| Ach Faisol | 240441100091 | Feature Developer (Beranda, list, pencarian, filter, gestur) |
| Revan Novanda Anandita Yahya | 240441100147 | QA & Dokumentasi (Koleksi Saya, pengujian, video) |

## Atribusi

Data dari [PokeAPI](https://pokeapi.co). Pokémon dan nama terkait adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company. MonDex adalah proyek kuliah tanpa tujuan komersial.
