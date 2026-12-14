# Konteks Proyek (update setiap ada keputusan baru)

_Terakhir diperbarui: 14 Des 2026 (MonDex, PRD, API)_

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
- Branch (fase awal): `feature/*` → PR langsung ke `main`, approval 1 (sejak 9 Des), CI wajib lolos. Squash and merge, branch GitHub terhapus otomatis. Branch `dev` sudah dihapus; 
- Line ending dikunci LF lewat `.gitattributes`.
- Otomatisasi GitHub (akun owner Pro): issue form + triage (label & assign dari `.github/team.json`), PR labeler + assign author + cek target, Flutter CI (format/analyze/test) wajib lolos, APK otomatis saat push ke `main`. Board Projects pakai workflow bawaan (auto-add, closed/merged → Done).
- `scripts/create_issues.sh` dihapus; issue baru wajib lewat template.

## Status repo
- [x] Repo GitHub private `pab-kelompok2` dibuat (owner: Ediputra07), branch `main`.
- [x] Scaffold Flutter di-commit, lalu dipindah dari `flutter_app/` ke root repo.
- [x] Semua anggota accept undangan collaborator (Ediputra07, DHANIKUSUMA, revan-corv, Yogawoy, AchFaisol).
- [x] Branch protection `main`.
- [x] 8 issue awal + board Projects dibuat (duplikat dihapus).
- [x] Username anggota diisi di `.github/team.json`.
- [ ] Status check `analyze-test` dijadikan wajib di branch protection.

## Peran (disepakati 9 Des)
- Edi: Tech Lead & Data (repo, CI/CD, review, models + services)
- Dhani: UI/UX Designer-Dev (tema, widget reusable)
- Yoga: Feature Dev A (navigasi, detail, fitur ekstra)
- Faisol: Feature Dev B (list + pencarian)
- Revan: QA & Docs (bookmark, uji di HP, bug report, README, video)

## Ide final (14 Des)
- **MonDex**: ensiklopedia Pokémon berbahasa Indonesia memakai **PokeAPI** (https://pokeapi.co/docs/v2), tanpa API key. Klaim di sheet kelas: kelompok 2.
- Cakupan: semua spesies (1.025 per Des 2026, dihitung dinamis dari `/pokemon-species?limit=1`).
- Fitur wajib: list (infinite scroll), pencarian nama/nomor (disaring di aplikasi), detail.
- Fitur pembeda: **Tim Saya** (maks 6, offline) dan **putar suara Pokémon** (`cries`, .ogg).
- Nama aplikasi: **MonDex** (dipilih 14 Des; menghindari merek dagang "Pokédex").
- Bonus (hanya jika semua selesai sebelum 22 Des): **Bandingkan dua Pokémon**.

## Dokumen
- `docs/PRD.md`: tujuan, fitur F1–F7 + bonus B1, di luar cakupan, kriteria selesai.
- `docs/API.md`: endpoint, field yang dipakai, alasan `/pokemon-species`, pencarian, error.
- README dirapikan jadi README standar (fitur, teknologi, cara menjalankan, struktur, tim). Alur Git, format commit, kepemilikan file, dan troubleshooting dipindah ke `CONTRIBUTING.md`.
- Salinan PRD dan API ada di folder Drive kelompok; **sumber utama tetap file di repo**.
- Wireframe tidak dibuat (diputuskan 14 Des). Undangan dosen ke repo ditunda; cek lagi sebelum pengumpulan karena link repo private tidak bisa dibuka tanpa akses.
- Belum: `docs/QA.md` + naskah video (Revan, mulai 22 Des).

## Lapisan data (Edi)
- `lib/services/poke_api_service.dart`: `fetchPage`, `fetchAllSpecies`, `search`, `fetchByType`, `fetchDetail`, `fetchSpecies`, `fetchEvolution`. Cache di memori, error jadi `PokeApiException` berpesan Indonesia.
- `lib/models/`: `PokemonSummary`, `PokemonDetail` (+ `PokemonStat`, `PokemonAbility`), `PokemonSpecies`, `EvolutionStage`.
- `lib/utils/`: `ApiConstants` (artwork dari id), `idFromUrl`, `PokemonLabels` (tipe & stats dalam bahasa Indonesia).
- Deskripsi spesies memakai bahasa Inggris (PokeAPI tidak punya teks Indonesia).

## Progres (14 Des)
- [x] PR dokumen (PRD, API) dan PR lapisan data masuk `main`.
- [ ] Yoga: PR kerangka navigasi (MonDex di MaterialApp + android:label, bottom nav Beranda/Tim Saya, layar kosong Home/Detail/Team, hapus `test/widget_test.dart` bawaan). Target merge 15–16 Des; Faisol dan Revan menunggu PR ini.
- [ ] Dhani: tema warna per tipe + PokemonCard, TypeChip, StatBar (bisa mulai sekarang).

## Catatan teknis
- Build pertama mengunduh NDK + Build-Tools (GB). Kalau gagal `UnknownHostException dl.google.com` → masalah DNS/jaringan; pindah ke hotspot HP.

## Timeline (revisi 14 Des)
- 14–16 Des: lapisan data + kerangka 3 layar.
- 17–22 Des: list/search/filter, detail + suara, Tim Saya.
- 23–26 Des: polish, tes di beberapa HP, build APK.
- 27–28 Des: video demo, README final, kumpulkan.
