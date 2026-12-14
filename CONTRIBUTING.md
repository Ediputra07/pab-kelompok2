# Panduan Kontribusi

Panduan kerja untuk anggota Kelompok 2. Cara menjalankan aplikasi ada di [README](README.md).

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

Setiap file punya satu pemilik agar PR jarang konflik.

| File / folder | Pemilik | Aturan |
|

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
