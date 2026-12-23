# Konteks Proyek (update setiap ada keputusan baru)

_Terakhir diperbarui: 23 Des 2026 (PRD 2.1: filter satu tipe, O5 dua bahasa, label tab Indonesia, #37 ditutup)_

## Tugas
- App mobile yang mengakses API publik: list + search + detail.
- Kelompok 2 (5 orang). Tenggat Google Classroom: **30 Des 2026**, target kumpul **29 Des**.
- Kumpul via Google Classroom: link repo GitHub + video YouTube unlisted ≤ 5 menit.

## Keputusan
- Stack: hanya Flutter (React Native dibatalkan, disepakati tim).
- Versi tim: **Flutter 3.47.8 (stable), Dart 3.13.7**. Jangan upgrade sendiri tanpa kesepakatan.
- Application ID sementara: `com.kelompok2.flutter_app` (nama package Dart tetap `flutter_app`, import: `package:flutter_app/...`).
- Boleh pakai API di luar daftar public-apis.
- Target device: mayoritas Android (sudah teruji jalan di HP Android 15 via USB).
- Branch: `feature/*` → PR langsung ke `main`, approval 1 (sejak 9 Des), CI wajib lolos. Squash and merge, branch GitHub terhapus otomatis. Branch `dev` sudah dihapus.
- Line ending dikunci LF lewat `.gitattributes`.
- Otomatisasi GitHub (akun owner Pro): issue form + triage (label & assign dari `.github/team.json`), PR labeler + assign author + cek target, Flutter CI (format/analyze/test) wajib lolos, APK otomatis saat push ke `main`. Board Projects pakai workflow bawaan (auto-add, closed/merged → Done).
- `scripts/create_issues.sh` dihapus; issue baru wajib lewat template.
- **Tidak boleh fork** (21 Des). PR dari fork tidak memicu CI dan tidak dapat label/assignee otomatis. Semua anggota kerja di branch repo utama; cara pindah ada di `CONTRIBUTING.md` > Persiapan Awal.
- Branch protection mewajibkan branch up to date dengan `main` sebelum merge (tombol **Update branch**).
- Claude Code: `CLAUDE.md` (mengimpor `AGENTS.md`) dan `.claude/settings.json` (izin perintah aman, blokir push ke `main`/force push/`reset --hard`). `.claude/settings.local.json` pribadi, tidak di-commit.
- **PRD v2.0 (23 Des) mengikuti desain Figma tim** ([Project Pokemon](https://www.figma.com/design/e2HM4VpDNIsOEoYsdKGNh3/Project-Pokemon)):
  - Navigasi 4 tab: Beranda, Mondéx, Koleksi, Kuis. Detail dibuka dari kartu di semua tab.
  - **Koleksi Saya** (Favorit + Dimiliki, tanpa batas jumlah, offline) menggantikan Tim Saya (maks 6).
  - Gestur kartu: ketuk = Detail, ketuk dua kali = Favorit, tekan lama = Koleksi.
  - **Quiz Tebak Siluet** (10 soal, 4 pilihan, skor).
  - Opsional O1–O5 (Battle Guide, filter lanjutan, quiz tambahan, splash screen, dua bahasa) hanya setelah F1–F10 selesai dan lolos QA.
- **Repo publik** (23 Des): dosen bisa membuka link repo tanpa diundang.
- **PRD 2.1 (23 Des):**
  - Filter tipe (F3) cukup **satu tipe** lewat chip, sesuai yang sudah jalan di tab Mondéx.
  - Filter **beberapa tipe sekaligus** dipindah ke opsional O2 (bottom sheet, bersama generasi dan urutan).
  - **O5 dua bahasa** (Indonesia/Inggris): opsional, dikerjakan paling belakang.
  - Label tab bahasa Indonesia: **Beranda, Mondéx, Koleksi, Kuis**. Dikerjakan Yoga (pemilik `main.dart`).
  - **#37 ditutup, bukan bug:** pagination otomatis 20 per halaman berjalan. Laporan "berhenti di #40" berasal dari salah paham soal tombol halaman.

## Status repo
- [x] Repo GitHub `pab-kelompok2` dibuat (owner: Ediputra07), branch `main`. Sekarang publik.
- [x] Scaffold Flutter di-commit, lalu dipindah dari `flutter_app/` ke root repo.
- [x] Semua anggota accept undangan collaborator (Ediputra07, DHANIKUSUMA, revan-corv, Yogawoy, AchFaisol).
- [x] Branch protection `main`.
- [x] 8 issue awal + board Projects dibuat (duplikat dihapus).
- [x] Username anggota diisi di `.github/team.json`.
- [x] Status check `analyze-test` wajib di branch protection.
- [x] 12 issue fitur MonDex dibuat (`issues_pokemon.sh`), issue usang ditutup.
- [x] Issue fitur PRD v2 dibuat (#37–#42), #6 dan #28 disesuaikan.

## Peran (disepakati 9 Des, disesuaikan PRD v2)
- Edi: Tech Lead & Data (repo, CI/CD, review, models + services, dokumen)
- Dhani: UI/UX Designer-Dev (tema, widget reusable, Quiz)
- Yoga: Feature Dev A (navigasi, detail + suara)
- Faisol: Feature Dev B (Beranda, list Mondéx, pencarian, filter, gestur kartu)
- Revan: QA & Docs (Koleksi Saya, uji di HP, bug report, README, video)

## Ide final (14 Des, direvisi 23 Des)
- **MonDex**: ensiklopedia Pokémon berbahasa Indonesia memakai **PokeAPI** (https://pokeapi.co/docs/v2), tanpa API key. Klaim di sheet kelas: kelompok 2.
- Cakupan: semua spesies (1.025 per Des 2026, dihitung dinamis dari `/pokemon-species?limit=1`).
- Fitur wajib: list (infinite scroll), pencarian nama/nomor (disaring di aplikasi), filter tipe, detail.
- Fitur pembeda (PRD v2): suara Pokémon, Koleksi Saya, Beranda, Quiz Tebak Siluet, gestur kartu, bahasa Indonesia.
- Nama aplikasi: **MonDex** (dipilih 14 Des; menghindari merek dagang "Pokédex").

## Dokumen
- `docs/PRD.md` (v2.1): tujuan, fitur F1–F10 + opsional O1–O5, di luar cakupan, layar, kriteria selesai, jadwal. **Sumber kebenaran.**
- `docs/API.md`: endpoint, field yang dipakai, alasan `/pokemon-species`, pencarian, error.
- README standar (fitur, teknologi, cara menjalankan, struktur, tim). Alur Git, format commit, kepemilikan file, dan troubleshooting ada di `CONTRIBUTING.md`.
- Salinan PRD dan API ada di folder Drive kelompok; **sumber utama tetap file di repo**.
- Wireframe diganti desain Figma tim (dipakai sejak PRD v2).
- `CLAUDE.md` + `.claude/settings.json`: aturan untuk Claude Code.
- Belum: `docs/QA.md` + naskah video (Revan).

## Lapisan data (Edi)
- `lib/services/poke_api_service.dart`: `fetchPage`, `fetchAllSpecies`, `search`, `fetchByType`, `fetchDetail`, `fetchSpecies`, `fetchEvolution`. Cache di memori, error jadi `PokeApiException` berpesan Indonesia.
- `lib/models/`: `PokemonSummary`, `PokemonDetail` (+ `PokemonStat`, `PokemonAbility`), `PokemonSpecies`, `EvolutionStage`.
- `lib/utils/`: `ApiConstants` (artwork dari id), `idFromUrl`, `PokemonLabels` (tipe & stats dalam bahasa Indonesia).
- Deskripsi spesies memakai bahasa Inggris (PokeAPI tidak punya teks Indonesia).

## Progres (23 Des)
Selesai:
- [x] Dokumen (PRD v1→v2, API), lapisan data, README/CONTRIBUTING.
- [x] Revan: `TeamProvider` + `PokemonSummary.toLocalJson/fromLocalJson` + 6 unit test (#32).
- [x] Faisol: layar list Mondéx, pencarian debounce, filter tipe (#33). Di-merge dengan bypass karena PR dari fork.
- [x] Yoga: kerangka navigasi 4 tab + layar placeholder Beranda, Koleksi, Kuis, Detail (#36).
- [x] #37 (infinite scroll berhenti di #40) ditutup: bukan bug.

Terbuka (sesuai issue):
- [ ] Edi: atribusi PokeAPI + rapikan pubspec (#42).
- [ ] Yoga: label tab bahasa Indonesia (Beranda, Mondéx, Koleksi, Kuis), layar detail tab About/Stats/Evolution + putar suara (#27).
- [ ] Faisol: Beranda sesuai Figma (#38), gestur kartu (#39), opsional filter lanjutan O2: beberapa tipe, generasi, urutan (#41).
- [ ] Revan: Koleksi Saya Favorit + Dimiliki (#6), README final + screenshot + video (#8), `docs/QA.md`.
- [ ] Dhani: tema + widget state (#4), komponen warna tipe/chip/stat bar (#25), Quiz Tebak Siluet (#40).
- [ ] Semua: onboarding clone & `flutter run` di HP (#7).
- [ ] Opsional: Battle Guide (#28), dua bahasa O5 (paling belakang, belum ada issue).

## Catatan teknis
- Masih ada PR lama dari fork? `gh pr checkout <nomor>` untuk tes lokal. VS Code bisa menanyakan "Trust fork": pilih Trust Fork Again.
- Build pertama mengunduh NDK + Build-Tools (GB). Kalau gagal `UnknownHostException dl.google.com` → masalah DNS/jaringan; pindah ke hotspot HP.

## Timeline (PRD v2, 23 Des)
- 14–22 Des: lapisan data, navigasi 4 tab, list + pencarian + filter.
- 23–26 Des: F4–F10 selesai.
- 27–28 Des: polish, QA di HP, opsional jika sempat, APK.
- 29 Des: video demo, README final, pengumpulan.
- 30 Des: cadangan (batas akhir Google Classroom).
