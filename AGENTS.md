# Panduan agen pemrograman

Berlaku untuk semua agen pemrograman di repositori ini.

## Konteks

- Tugas kuliah: app mobile yang memakai API publik. Wajib ada **list, search, dan detail**.
- Proyek Flutter ada di root repo (tim sepakat hanya Flutter).
- Tim berisi mahasiswa yang baru belajar Flutter: tulis kode **sederhana dan mudah dijelaskan saat demo**.

## Teknologi

- Flutter stable + Dart, lint `flutter_lints`.
- HTTP: package `http`. Jangan pakai `dio` tanpa diskusi.
- State: `setState` / `FutureBuilder` dulu, `provider` untuk state yang dipakai lintas layar. Jangan pakai Riverpod/Bloc/GetX.
- Navigasi: `Navigator.push` / `MaterialPageRoute`.
- Penyimpanan lokal: `shared_preferences`.
- Gambar: `cached_network_image` (cache gambar artwork).
- Audio: `audioplayers` (suara Pokémon / cry).

## Struktur `lib/`

```text
main.dart
models/     # class data + fromJson/toJson
services/   # semua panggilan API
providers/  # ChangeNotifier
screens/    # satu file per layar, akhiran _screen.dart
  home_screen.dart, pokemon_list_screen.dart, collection_screen.dart, quiz_screen.dart
  detail/   # layar yang punya banyak bagian boleh pakai subfolder sendiri
theme/      # tema aplikasi (app_theme.dart)
widgets/    # komponen reusable
utils/      # konstanta, helper
```

Lihat [kepemilikan file](CONTRIBUTING.md#kepemilikan-file) sebelum mengedit.

## Aturan perubahan

- Jangan fork; kerja di branch repo utama.
- Nama file `snake_case.dart`, class `PascalCase`, variabel `camelCase`.
- URL API hanya di `services/` atau `utils/constants.dart`.
- Setiap layar yang memanggil API wajib menangani loading, error (dengan tombol coba lagi), dan data kosong.
- Jangan menambah dependency baru tanpa menulisnya di deskripsi PR.
- Jangan commit API key, file `.env`, atau data pribadi asli (NIK, foto KTP, dll). Pakai data dummy.
- Perubahan kecil per PR; satu PR = satu fitur.
