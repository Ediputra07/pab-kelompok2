# Konteks Proyek (update setiap ada keputusan baru)

_Terakhir diperbarui: 8 Des 2026_

## Tugas
- App mobile yang mengakses API publik: list + search + detail.
- Kelompok 2 (5 orang). Deadline: akhir Desember 2026.
- Kumpul via Google Classroom: link repo GitHub private + video YouTube unlisted ≤ 5 menit.

## Keputusan
- Stack: hanya Flutter (React Native dibatalkan, disepakati tim).
- Versi tim: **Flutter 3.47.8 (stable), Dart 3.13.7**. Jangan upgrade sendiri tanpa kesepakatan.
- Application ID sementara: `com.kelompok2.flutter_app` (nama package Dart tetap `flutter_app`, import: `package:flutter_app/...`).
- Boleh pakai API di luar daftar public-apis.
- Target device: mayoritas Android (sudah teruji jalan di HP Android 15 via USB).
- Branch (fase awal): `feature/*` → PR langsung ke `main`, approval 0, CI wajib lolos. Squash and merge, branch GitHub terhapus otomatis. Branch `dev` sudah dihapus; naikkan approval `main` jadi 1 saat anggota mulai mengerjakan fitur.
- Line ending dikunci LF lewat `.gitattributes`.
- Otomatisasi GitHub (akun owner Pro): issue form + triage (label & assign dari `.github/team.json`), PR labeler + assign author + cek target, Flutter CI (format/analyze/test) wajib lolos, APK otomatis saat push ke `main`. Board Projects pakai workflow bawaan (auto-add, closed/merged → Done).
- `scripts/create_issues.sh` dihapus; issue baru wajib lewat template.

## Status repo
- [x] Repo GitHub private `pab-kelompok2` dibuat (owner: Ediputra07), branch `main`.
- [x] Scaffold Flutter di-commit, lalu dipindah dari `flutter_app/` ke root repo.
- [ ] Semua anggota accept undangan collaborator.
- [x] Branch protection `main`.
- [x] 8 issue awal + board Projects dibuat (duplikat dihapus).
- [ ] Isi username anggota di `.github/team.json`, lalu jalankan Issue triage manual.
- [ ] Status check `analyze-test` dijadikan wajib di branch protection.
- [ ] **Undang dosen sebagai collaborator — WAJIB sebelum pengumpulan** (repo private tidak bisa dilihat tanpa undangan).

## Peran (disepakati 9 Des)
- Edi: Tech Lead & Data (repo, CI/CD, review, models + services)
- Dhani: UI/UX Designer-Dev (wireframe, tema, widget reusable)
- Yoga: Feature Dev A (navigasi, detail, fitur ekstra)
- Faisol: Feature Dev B (list + pencarian)
- Revan: QA & Docs (bookmark, uji di HP, bug report, README, video)

## Belum diputuskan
- Ide/API final. Kandidat: Quran Cloud (aman), Info Wilayah + decoder NIK lokal (unik), Open Food Facts + scan barcode (ambisius).
- Nama aplikasi.

## Catatan teknis
- Build pertama mengunduh NDK + Build-Tools (GB). Kalau gagal `UnknownHostException dl.google.com` → masalah DNS/jaringan; pindah ke hotspot HP.

## Timeline
- 8–14 Des: kunci API, setup repo, models + services, kerangka layar.
- 15–21 Des: list, search, detail, bookmark.
- 22–27 Des: polish, tes di HP, build APK, video, README.
