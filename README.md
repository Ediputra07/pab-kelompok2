# MonDex

Ensiklopedia Pokémon berbahasa Indonesia untuk Android. Dibuat dengan Flutter, data dari [PokeAPI](https://pokeapi.co).

Tugas akhir mata kuliah Pemrograman Aplikasi Bergerak, Kelompok 2, Sistem Informasi, Fakultas Teknik, Universitas Trunojoyo Madura.

## Fitur

- **Daftar Pokémon**: semua spesies, urut nomor, dimuat bertahap saat di-scroll.
- **Pencarian**: berdasarkan sebagian nama (`pika`) atau nomor (`25`, `#025`).
- **Filter tipe**: tampilkan Pokémon dengan tipe tertentu, misalnya Api atau Air.
- **Detail**: deskripsi, kategori, tinggi, berat, kemampuan, stats, dan rantai evolusi.
- **Suara Pokémon**: putar suara khas tiap Pokémon dari layar detail.
- **Tim Saya**: simpan hingga 6 Pokémon favorit, tetap ada walau aplikasi ditutup.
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

APK terbaru dibuat otomatis setiap ada perubahan di `main`: buka tab **Actions**, pilih run terakhir **Flutter CI**, lalu unduh di bagian **Artifacts**.

## Struktur Proyek

```
lib/
├── main.dart
├── models/      bentuk data dari PokeAPI
├── services/    pemanggilan API dan cache
├── providers/   state bersama (Tim Saya)
├── screens/     satu folder per layar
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
| Dhani Kusuma Prasetyo | 240441100079 | UI/UX Designer-Dev |
| Mohammad Yoga Saputra | 240441100090 | Feature Developer (navigasi, detail, suara) |
| Ach Faisol | 240441100091 | Feature Developer (list, pencarian, filter) |
| Revan Novanda Anandita Yahya | 240441100147 | QA & Dokumentasi (Tim Saya, pengujian, video) |

## Atribusi

Data dari [PokeAPI](https://pokeapi.co). Pokémon dan nama terkait adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company. MonDex adalah proyek kuliah tanpa tujuan komersial.
