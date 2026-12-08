# AGENTS.md — aturan untuk AI coding agent

Berlaku untuk Copilot, Claude Code, Cursor, dan agent lain di repo ini.

## Konteks
- Tugas kuliah: app mobile yang memakai API publik. Wajib ada **list, search, dan detail**.
- Deliverable utama: `flutter_app/`. Jangan ubah `rn_app/` kecuali diminta.
- Tim berisi mahasiswa yang baru belajar Flutter: tulis kode **sederhana dan mudah dijelaskan saat demo**.

## Stack Flutter
- Flutter stable + Dart, lint `flutter_lints`.
- HTTP: package `http`. Jangan pakai `dio` tanpa diskusi.
- State: `setState` / `FutureBuilder` dulu, `provider` untuk state yang dipakai lintas layar. Jangan pakai Riverpod/Bloc/GetX.
- Navigasi: `Navigator.push` / `MaterialPageRoute`.
- Penyimpanan lokal: `shared_preferences`.

## Struktur `flutter_app/lib/`
```
main.dart
models/     # class data + fromJson/toJson
services/   # semua panggilan API (satu-satunya tempat ada URL)
providers/  # ChangeNotifier
screens/    # satu file per layar, akhiran _screen.dart
widgets/    # komponen reusable
utils/      # konstanta, helper
```

## Aturan
- Nama file `snake_case.dart`, class `PascalCase`, variabel `camelCase`.
- URL API hanya di `services/` atau `utils/constants.dart`.
- Setiap layar yang memanggil API wajib menangani loading, error (dengan tombol coba lagi), dan data kosong.
- Jangan menambah dependency baru tanpa menulisnya di deskripsi PR.
- Jangan commit API key, file `.env`, atau data pribadi asli (NIK, foto KTP, dll). Pakai data dummy.
- Perubahan kecil per PR; satu PR = satu fitur.
