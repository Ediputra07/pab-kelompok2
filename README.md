# MonDex

Ensiklopedia Pokémon berbahasa Indonesia untuk Android, dibuat dengan Flutter dan data dari [PokeAPI](https://pokeapi.co).
Tugas akhir Pemrograman Aplikasi Bergerak, Kelompok 2, SI FT UTM.

**Fitur:** list semua Pokémon, pencarian nama/nomor, filter tipe, detail (info, stats, evolusi), putar suara Pokémon, dan Tim Saya (6 Pokémon, tersimpan offline).
Rincian ada di [docs/PRD.md](docs/PRD.md); catatan API di [docs/API.md](docs/API.md).

---

## Anggota

| Nama | NIM | Peran | Tanggung jawab utama |
|---|---|---|---|
| Edi Putra | 240441100011 | Tech Lead & Data | Repo, CI/CD, review/merge, lapisan data PokeAPI (`models`, `services`) |
| Dhani Kusuma Prasetyo | 240441100079 | UI/UX Designer-Dev | Wireframe, tema warna per tipe, kartu Pokémon, chip tipe, bar stats |
| Mohammad Yoga Saputra | 24041100090 | Feature Dev A | Navigasi, layar detail (Info/Stats/Evolusi), suara Pokémon |
| Ach Faisol | 240441100091 | Feature Dev B | Layar list, pencarian, filter tipe |
| Revan Novanda Anandita Yahya | 240441100147 | QA & Docs | Tim Saya, pengujian di HP, laporan bug, README, video demo |

Detail tugas ada di tab **Issues** dan papan **Projects** GitHub.

---

## Urutan Kerja dan Kepemilikan File

Lapisan data dibuat lebih dulu sebagai kontrak; setelah itu semua anggota bekerja paralel.

| Tahap | Tanggal | Pekerjaan | Bergantung pada |
|---|---|---|---|
| 0 | 14–15 Des | **Edi:** lapisan data (`models`, `services`, `utils`, dependency) | - |
| 0 | 14–15 Des | **Dhani:** wireframe di Figma | - |
| 0 | 15–16 Des | **Yoga:** navigasi + layar kosong (Beranda, Detail, Tim Saya) | Lapisan data |
| 1 | 16–17 Des | **Dhani:** tema warna per tipe, `PokemonCard`, `TypeChip`, `StatBar` | Lapisan data |
| 2 | 17–22 Des | **Faisol:** list, pencarian, filter tipe | Navigasi, komponen Dhani |
| 2 | 17–22 Des | **Yoga:** detail + suara | Navigasi, komponen Dhani |
| 2 | 17–22 Des | **Revan:** Tim Saya | Navigasi |
| 3 | 23–26 Des | **Semua:** polish, uji di HP (dipimpin Revan), APK | Tahap 2 |
| 4 | 27–28 Des | **Revan + semua:** video demo, README final | Tahap 3 |

Sambil menunggu komponen orang lain, pakai widget sederhana dulu lalu ganti setelah komponennya di-merge.

**Kepemilikan file** (untuk menghindari konflik):

| File / folder | Pemilik | Aturan |
|---|---|---|
| `pubspec.yaml` | Edi | Butuh package baru? Minta lewat komentar issue, jangan tambah sendiri |
| `lib/main.dart`, routing | Yoga | Mendaftarkan provider atau rute baru? Minta ke Yoga |
| `lib/models/`, `lib/services/`, `lib/utils/` | Edi | Perlu field atau method baru? Buka issue |
| `lib/widgets/`, tema | Dhani | |
| `lib/screens/home/` | Faisol | |
| `lib/screens/detail/` | Yoga | |
| `lib/screens/team/`, `lib/providers/team_provider.dart` | Revan | |
| `docs/` | Edi (PRD, API, CONTEXT), Revan (QA) | |

---

## Mulai Pertama Kali (sekali saja)

**1. Samakan versi Flutter** — tim memakai **Flutter 3.47.8**:
```bash
flutter --version
```

**2. Clone repo:**
```bash
git clone https://github.com/Ediputra07/pab-kelompok2.git
cd pab-kelompok2
```

**3. Jalankan aplikasi di HP:**
```bash
flutter pub get
flutter run
```
HP Android: aktifkan **Developer options → USB debugging**, colok kabel data, lalu izinkan popup di HP.
Cek HP terdeteksi dengan `flutter devices`.

> Build pertama lama (5–10 menit) karena mengunduh NDK & Build-Tools. Pakai internet yang stabil.

---

## Alur Kerja Harian

> Branch `main` **dikunci**. Semua perubahan wajib lewat **Pull Request (PR)** dan lolos CI.

**1. Ambil kode terbaru dari `main`**
```bash
git switch main
git pull --prune
```

**2. Buat branch baru untuk tugasmu**
```bash
git switch -c feature/nama-fitur
```
Contoh nama branch: `feature/search-bar`, `feature/bookmark`, `fix/detail-crash`, `docs/readme`.

**3. Kerjakan, rapikan format, lalu simpan perubahan**
```bash
dart format lib test && flutter analyze
git add .
git commit -m "feat: tambah search bar dengan debounce"
```

**4. Kirim ke GitHub**
```bash
git push -u origin feature/nama-fitur
```

**5. Buka Pull Request**
- Buka repo di GitHub → klik **Compare & pull request**.
- Pastikan arahnya **`base: main` ← `compare: feature/nama-fitur`**.
- Isi template PR, pilih 1 reviewer.
- Setelah CI hijau (dan di-approve, kalau diwajibkan) → **Squash and merge**. Branch di GitHub terhapus otomatis.

**6. Kembali ke `main` dan bersihkan branch lama di laptop**
```bash
git switch main
git pull --prune
git for-each-ref --format '%(refname:short) %(upstream:track)' refs/heads | awk '$2=="[gone]"{print $1}' | xargs -r git branch -D
```
Perintah terakhir menghapus branch lokal yang branch GitHub-nya sudah dihapus (sudah di-merge).

---

## Otomatisasi GitHub

| Kejadian | Yang terjadi otomatis |
|---|---|
| Buat issue lewat template **Tugas** | Label sesuai Area, di-assign ke PIC, masuk board Projects |
| Buka PR | Label sesuai folder yang diubah, di-assign ke pembuat PR |
| PR ke `main` | CI menjalankan format check, `flutter analyze`, `flutter test`. PR tidak bisa di-merge kalau gagal |
| Push/merge ke `main` | APK dibuat otomatis, unduh di tab **Actions** > run terakhir > **Artifacts** |
| Issue ditutup / PR di-merge | Kartu di board pindah ke **Done** |

Kalau CI gagal: buka tab **Actions**, klik run yang merah, baca step yang gagal, perbaiki di branch yang sama lalu push lagi.

---

## Format Pesan Commit

| Awalan | Dipakai untuk | Contoh |
|---|---|---|
| `feat:` | fitur baru | `feat: tambah layar detail` |
| `fix:` | perbaikan bug | `fix: crash saat data kosong` |
| `ui:` | ubah tampilan | `ui: perbaiki warna tombol` |
| `docs:` | dokumentasi | `docs: update cara run` |
| `chore:` | setup/konfigurasi | `chore: tambah package http` |

---

## Struktur Folder

```
pab-kelompok2/
├── lib/
│   ├── main.dart
│   ├── models/     ← bentuk data (fromJson)
│   ├── services/   ← panggil API (URL hanya di sini)
│   ├── providers/  ← state bersama (bookmark, dll)
│   ├── screens/    ← satu file per layar
│   └── widgets/    ← komponen yang dipakai ulang
├── test/           ← unit & widget test
├── android/ ios/   ← konfigurasi platform (jarang disentuh)
├── pubspec.yaml    ← daftar package
├── docs/           ← PRD, catatan API, konteks proyek, checklist QA
├── .github/        ← template issue/PR, workflow CI/CD
└── AGENTS.md       ← aturan untuk AI coding (Copilot, Claude, Cursor)
```

---

## Masalah yang Sering Terjadi

| Masalah | Solusi |
|---|---|
| `flutter: command not found` | Tambahkan `C:\src\flutter\bin` ke PATH, lalu buka ulang terminal |
| HP tidak muncul di `flutter devices` | Ganti kabel/port, aktifkan USB debugging, klik *Allow* di HP |
| Build gagal `UnknownHostException dl.google.com` | Masalah DNS/jaringan → pindah ke hotspot HP |
| `git push` ditolak ke `main` | Normal, branch dikunci. Push ke branch `feature/...` lalu buat PR |
| CI gagal di step format | Jalankan `dart format lib test`, commit, push lagi |
| CI gagal di `flutter test` | Biasanya `test/widget_test.dart` masih mengetes counter bawaan. Sesuaikan atau hapus tes itu |
| Konflik saat merge | Jangan panik, kabari di grup sebelum menyelesaikan |

---

## Atribusi

Data dari [PokeAPI](https://pokeapi.co). Pokémon dan nama terkait adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company. MonDex adalah proyek kuliah tanpa tujuan komersial.

---

## Pengumpulan

- Link repo GitHub (private) — dosen diundang sebagai collaborator.
- Video demo YouTube (unlisted), maksimal 5 menit: _menyusul_.
