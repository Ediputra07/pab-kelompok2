# Panduan Kontribusi

Panduan kerja untuk anggota Kelompok 2. Cara menjalankan aplikasi ada di [README](README.md).

## Persiapan Awal (sekali saja)

**Jangan fork.** Semua anggota adalah collaborator, jadi kerja langsung di repo utama. PR dari fork tidak memicu CI dan tidak mendapat label/assignee otomatis.

```bash
git clone https://github.com/Ediputra07/pab-kelompok2.git
cd pab-kelompok2
flutter pub get
```

Sudah terlanjur clone dari fork? Cukup ganti alamat `origin`, tidak perlu clone ulang:
```bash
git remote set-url origin https://github.com/Ediputra07/pab-kelompok2.git
git fetch origin
git switch main
git pull
```
Untuk branch kerja yang belum di-PR: `git switch <branch>`, `git merge origin/main`, `git push -u origin <branch>`.

Cek di halaman PR: arahnya harus `Ediputra07:main <- Ediputra07:<branch>`. Kalau tertulis `namamu:<branch>`, berarti masih dari fork.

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
Contoh nama branch: `feature/search-bar`, `feature/team`, `fix/detail-crash`, `docs/readme`.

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

## Kepemilikan File

Setiap file punya satu pemilik agar PR jarang konflik. Perlu mengubah file milik orang lain? Minta lewat komentar issue atau kabari pemiliknya dulu. File tes (`test/`) mengikuti pemilik file yang dites.

| File / folder | Pemilik | Aturan |
|---|---|---|
| `lib/main.dart` (termasuk `MainNavigation`, 4 tab) | Yoga | Mendaftarkan provider atau rute baru? Minta ke Yoga |
| `lib/screens/detail/pokemon_detail_screen.dart` | Yoga | |
| `lib/screens/home_screen.dart` | Faisol | |
| `lib/screens/pokemon_list_screen.dart` (tab Mondéx) | Faisol | |
| `lib/widgets/pokemon_card.dart`, `lib/widgets/pokemon_search_bar.dart`, `lib/widgets/pokemon_type_filter.dart` | Faisol | |
| `lib/screens/collection_screen.dart` | Revan | |
| `lib/providers/team_provider.dart`, `lib/providers/collection_provider.dart` (akan dibuat) | Revan | Provider koleksi (Favorit + Dimiliki) menggantikan `TeamProvider` |
| `lib/screens/quiz_screen.dart` | Dhani | |
| `lib/theme/app_theme.dart` (akan dibuat) | Dhani | Tema saat ini masih tertulis di `main.dart`; pindahkan ke sini bersama Yoga |
| `lib/widgets/type_chip.dart`, `lib/widgets/stat_bar.dart` (akan dibuat) | Dhani | |
| `lib/models/`, `lib/services/`, `lib/utils/` | Edi | Perlu field atau method baru? Buka issue |
| `pubspec.yaml`, `pubspec.lock` | Edi | Butuh package baru? Minta lewat komentar issue, jangan tambah sendiri |
| `docs/PRD.md`, `docs/API.md`, `docs/CONTEXT.md` | Edi | |
| `docs/QA.md` (akan dibuat) | Revan | |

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
| PR menunjukkan `namamu:branch`, Checks 0, tidak ada label otomatis | PR dari fork. Ikuti **Persiapan Awal**, push branch ke repo utama, buka PR baru, tutup yang lama |
| `git switch <branch>` error `invalid reference` | Branch belum di-fetch: `git fetch origin`. Kalau PR dari fork: `gh pr checkout <nomor-PR>` |
| PR minta **Update branch** sebelum merge | `main` sudah maju. Klik **Update branch**, tunggu CI hijau. Kalau ada konflik: `git merge origin/main` di laptop, selesaikan, push |
| `git push` ditolak setelah Update branch | Remote punya commit baru. Jalankan `git pull` dulu, lalu push |
