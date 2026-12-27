# Rilis Android

## Instalasi dan pembaruan

1. Buka [GitHub Releases](https://github.com/Ediputra07/pab-kelompok2/releases). Pilih versi yang akan diuji. Versi bertanda **Pre-release** masih dalam pengujian.
2. Unduh APK dan berkas `.apk.sha256` dari tag yang sama. Di Git Bash, jalankan pemeriksaan berikut dari folder unduhan.

   ```bash
   sha256sum -c MonDex-v1.0.0-beta.2.apk.sha256
   ```

3. Pastikan hasilnya `OK`. Buka APK di Android dan ikuti petunjuk pemasangan. Untuk memperbarui, pasang APK bertanda tangan yang sama dengan nomor build lebih tinggi di atas aplikasi lama.
4. Buka Koleksi dan periksa kembali Favorit serta Dimiliki. Menghapus aplikasi akan menghapus data lokal.

Untuk menerima pemberitahuan di GitHub, pilih **Watch → Custom → Releases** di halaman repositori. Buka pemberitahuan dan pasang APK baru saat tersedia. Jika tanda tangan berbeda, periksa apakah instalasi lama berasal dari artefak pengujian.

### Verifikasi sertifikat

Jika Android menolak pembaruan, periksa APK dengan [apksigner](https://developer.android.com/tools/apksigner) dari Android SDK Build Tools di PATH. Jalankan di folder unduhan.

```bash
apksigner verify --print-certs MonDex-v1.0.0-beta.2.apk
```

Cocokkan nilai `Signer #1 certificate SHA-256 digest` dengan sidik jari sertifikat rilis beta 2 berikut.

```text
e556d5122764837d07f5408b7e564e2cd7cf676029ab2ad27fd7475762f747b8
```

SHA-256 berkas berubah setiap kali APK dibangun. Sidik jari sertifikat mengidentifikasi penandatangan APK dan tetap sama selama tim menggunakan kunci rilis yang sama.

## Patch aplikasi

Status Shorebird masih dalam evaluasi. APK beta 2 dibuat dengan Flutter CI. Untuk menerima patch Dart, pengguna perlu memasang satu rilis awal yang dibangun dengan Shorebird dan ditandatangani dengan kunci MonDex. Perubahan kode Android native atau versi Flutter memerlukan APK baru.

Sebelum uji coba, tetapkan pemilik akun tim, periksa dukungan versi Flutter, dan siapkan autentikasi CI. Uji pembaruan di dua HP serta pastikan Koleksi tetap tersimpan setelah aplikasi dibuka kembali. [Panduan rilis APK](https://docs.shorebird.dev/code-push/release/) · [Integrasi GitHub](https://docs.shorebird.dev/code-push/ci/github/)

## Pemicu GitHub Actions

| Peristiwa | Hasil |
| --- | --- |
| PR ke `main` | [Flutter CI](../.github/workflows/flutter-ci.yml) memeriksa format, analisis, dan tes. Langkah `build-apk` dilewati. |
| Push ke `main` | CI membuat APK uji kecuali seluruh perubahan hanya menyentuh Markdown, `docs/` atau templat issue. Run terbaru dapat membatalkan run lama pada branch yang sama. |
| **Run workflow** pada Flutter CI | Menjalankan pemeriksaan dan build APK uji untuk ref yang dipilih. |
| Push tag `v*` | [Android Release](../.github/workflows/android-release.yml) memeriksa tag, memanggil Flutter CI, menandatangani APK, memverifikasi sertifikat dan manifest, lalu menerbitkan APK beserta SHA-256. |

Untuk APK uji, masuk ke [Flutter CI](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/flutter-ci.yml), pilih run yang berhasil, lalu ekstrak `apk-<SHA>`. Artefak `app-release.apk` memakai kunci debug dan tersedia 14 hari. Gunakan satu sumber APK untuk kedua perangkat [QA](QA.md).

## Menerbitkan versi

1. Naikkan versi dan nomor build di `pubspec.yaml` melalui PR. Misalnya, setelah `1.0.0-beta.2+3` gunakan `1.0.0-beta.3+4`. Pastikan perubahan masuk ke `main` dan CI berhasil.
2. Cocokkan SHA dengan commit yang akan dirilis. Tag memakai awalan `v` tanpa bagian `+build`. Contoh Git Bash untuk beta berikutnya.

   ```bash
   git fetch origin main --tags
   git log -1 --oneline origin/main
   git show origin/main:pubspec.yaml | grep '^version:'
   git tag -a v1.0.0-beta.3 origin/main -m "MonDex v1.0.0-beta.3"
   git push origin refs/tags/v1.0.0-beta.3
   ```

3. Pantau [Android Release](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/android-release.yml). Tag `alpha`, `beta`, dan `rc` bernomor menghasilkan prarilis. Gunakan bentuk `v1.0.0` untuk versi stabil.
4. Cocokkan SHA commit, unduh kedua berkas, dan periksa checksum. Jika layanan gagal sementara, ulangi run tag yang sama setelah memeriksa status rilis. Jika perlu perubahan kode, naikkan versi dan buat tag baru. Pertahankan tag yang sudah terbit.

## Penandatanganan

Environment `android-release` membatasi akses ke tag `v*`. Pengelola menyimpan keystore dan kata sandi di GitHub Secrets serta sidik jari sertifikat di variabel environment. Pertahankan ID aplikasi dan kunci rilis. Simpan cadangan kunci di luar repositori.
