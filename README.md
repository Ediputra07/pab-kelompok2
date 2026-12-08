# PAB Kelompok 2 — Tugas Akhir Pemrograman Aplikasi Bergerak

Aplikasi mobile yang mengakses API publik: **list data, pencarian, dan halaman detail**.
Mata kuliah Pemrograman Aplikasi Bergerak — SI FT UTM (dosen: Firmansyah Adiputra).

> **Deliverable utama = `flutter_app/`.** Folder `rn_app/` hanya eksperimen (React Native + Expo) dan tidak dinilai.

## Anggota

| Nama | NIM | Peran |
|---|---|---|
| Dhani Kusuma Prasetyo | 240441100079 | List + search |
| Revan Novanda Anandita Yahya | 240441100147 | Bookmark / fitur ekstra |
| Edi Putra | 240441100011 | Owner repo, models + services, review PR |
| Mohammad Yoga Saputra | 24041100090 | Tech lead, detail screen, eksperimen RN |
| Ach Faisol | 240441100091 | Tema UI, state loading/error/empty, README, video |

## Struktur

```
flutter_app/   # aplikasi utama (Flutter + Dart)
rn_app/        # eksperimen React Native + Expo (opsional)
docs/          # konteks proyek, keputusan, catatan API
AGENTS.md      # aturan untuk AI coding agent (Copilot, Claude Code, Cursor)
```

## Menjalankan (Flutter)

```bash
cd flutter_app
flutter pub get
flutter run            # HP Android: aktifkan USB debugging / wireless debugging
```

## Alur kerja Git

1. Jangan push langsung ke `main`.
2. Buat branch dari `dev`: `feature/<nama-fitur>` atau `fix/<nama-bug>`.
3. Commit: `feat: ...`, `fix: ...`, `docs: ...`, `refactor: ...`, `chore: ...`.
4. Buka Pull Request ke `dev`, minimal 1 reviewer approve.
5. `dev` → `main` hanya saat milestone stabil.

## Pengumpulan

- Repo GitHub (private) — dosen diundang sebagai collaborator.
- Video demo YouTube (unlisted), maksimal 5 menit: _link menyusul_.
