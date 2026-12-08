# PAB Kelompok 2 — Tugas Akhir Pemrograman Aplikasi Bergerak

Aplikasi mobile Flutter yang mengambil data dari **API publik**, dengan fitur **list, pencarian, dan detail**.
Mata kuliah Pemrograman Aplikasi Bergerak — SI FT UTM.

> Yang dinilai hanya folder **`flutter_app/`**. Folder `rn_app/` cuma eksperimen.

---

## Anggota

| Nama | NIM | Tugas utama |
|---|---|---|
| Dhani Kusuma Prasetyo | 240441100079 | Layar list + pencarian |
| Revan Novanda Anandita Yahya | 240441100147 | Bookmark / fitur tambahan |
| Edi Putra | 240441100011 | Owner repo, API (models + services), review PR |
| Mohammad Yoga Saputra | 24041100090 | Tech lead, navigasi, layar detail |
| Ach Faisol | 240441100091 | Tema UI, widget loading/error/empty, README, video |

Detail tugas ada di tab **Issues** dan papan **Projects** GitHub.

---

## Mulai Pertama Kali (sekali saja)

**1. Samakan versi Flutter** — tim memakai **Flutter 3.47.8**:
```bash
flutter --version
```

**2. Clone repo dan masuk ke branch `dev`:**
```bash
git clone https://github.com/Ediputra07/pab-kelompok2.git
cd pab-kelompok2
git switch dev
```

**3. Jalankan aplikasi di HP:**
```bash
cd flutter_app
flutter pub get
flutter run
```
HP Android: aktifkan **Developer options → USB debugging**, colok kabel data, lalu izinkan popup di HP.
Cek HP terdeteksi dengan `flutter devices`.

> Build pertama lama (5–10 menit) karena mengunduh NDK & Build-Tools. Pakai internet yang stabil.

---

## Alur Kerja Harian

> Branch `main` dan `dev` **dikunci**. Semua perubahan wajib lewat **Pull Request (PR)**.

**1. Ambil kode terbaru dari `dev`**
```bash
git switch dev
git pull
```

**2. Buat branch baru untuk tugasmu**
```bash
git switch -c feature/nama-fitur
```
Contoh nama branch: `feature/search-bar`, `feature/bookmark`, `fix/detail-crash`, `docs/readme`.

**3. Kerjakan, lalu simpan perubahan**
```bash
git add .
git commit -m "feat: tambah search bar dengan debounce"
```

**4. Kirim ke GitHub**
```bash
git push -u origin feature/nama-fitur
```

**5. Buka Pull Request**
- Buka repo di GitHub → klik **Compare & pull request**.
- Pastikan arahnya **`base: dev` ← `compare: feature/nama-fitur`** (bukan ke `main`).
- Isi template PR, pilih 1 reviewer.
- Setelah di-approve → **Merge**, lalu hapus branch-nya.

**6. Kembali ke `dev` untuk tugas berikutnya**
```bash
git switch dev
git pull
```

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
├── flutter_app/        ← aplikasi utama
│   └── lib/
│       ├── main.dart
│       ├── models/     ← bentuk data (fromJson)
│       ├── services/   ← panggil API (URL hanya di sini)
│       ├── providers/  ← state bersama (bookmark, dll)
│       ├── screens/    ← satu file per layar
│       └── widgets/    ← komponen yang dipakai ulang
├── rn_app/             ← eksperimen React Native (opsional)
├── docs/CONTEXT.md     ← keputusan & status proyek
├── scripts/            ← script bantu
└── AGENTS.md           ← aturan untuk AI coding (Copilot, Claude, Cursor)
```

---

## Masalah yang Sering Terjadi

| Masalah | Solusi |
|---|---|
| `flutter: command not found` | Tambahkan `C:\src\flutter\bin` ke PATH, lalu buka ulang terminal |
| HP tidak muncul di `flutter devices` | Ganti kabel/port, aktifkan USB debugging, klik *Allow* di HP |
| Build gagal `UnknownHostException dl.google.com` | Masalah DNS/jaringan → pindah ke hotspot HP |
| `git push` ditolak ke `main`/`dev` | Normal, branch dikunci. Push ke branch `feature/...` lalu buat PR |
| Konflik saat merge | Jangan panik, kabari di grup sebelum menyelesaikan |

---

## Pengumpulan

- Link repo GitHub (private) — dosen diundang sebagai collaborator.
- Video demo YouTube (unlisted), maksimal 5 menit: _menyusul_.
