# Konteks Proyek (update setiap ada keputusan baru)

_Terakhir diperbarui: 8 Des 2026_

## Tugas
- App mobile yang mengakses API publik: list + search + detail.
- Kelompok 2 (5 orang). Deadline: akhir Desember 2026.
- Kumpul via Google Classroom: link repo GitHub private + video YouTube unlisted ≤ 5 menit.

## Keputusan
- Stack utama: Flutter. `rn_app/` = eksperimen Yoga, tidak dinilai.
- Versi tim: **Flutter 3.47.8 (stable), Dart 3.13.7**. Jangan upgrade sendiri tanpa kesepakatan.
- Application ID sementara: `com.kelompok2.flutter_app`.
- Boleh pakai API di luar daftar public-apis.
- Target device: mayoritas Android (sudah teruji jalan di HP Android 15 via USB).
- Branch: `main` (stabil), `dev` (integrasi), `feature/*` → PR ke `dev`, minimal 1 approval.
- Line ending dikunci LF lewat `.gitattributes`.

## Status repo
- [x] Repo GitHub private `pab-kelompok2` dibuat (owner: Ediputra07), branch `main` + `dev`.
- [x] `flutter_app` scaffold di-commit.
- [ ] Semua anggota accept undangan collaborator.
- [ ] Branch protection `main` & `dev`.
- [ ] Issues + papan Projects.
- [ ] **Undang dosen sebagai collaborator — WAJIB sebelum pengumpulan** (repo private tidak bisa dilihat tanpa undangan).

## Belum diputuskan
- Ide/API final. Kandidat: Quran Cloud (aman), Info Wilayah + decoder NIK lokal (unik), Open Food Facts + scan barcode (ambisius).
- Nama aplikasi.

## Catatan teknis
- Build pertama mengunduh NDK + Build-Tools (GB). Kalau gagal `UnknownHostException dl.google.com` → masalah DNS/jaringan; pindah ke hotspot HP.

## Timeline
- 8–14 Des: kunci API, setup repo, models + services, kerangka layar.
- 15–21 Des: list, search, detail, bookmark.
- 22–27 Des: polish, tes di HP, build APK, video, README.
