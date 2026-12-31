# Rilis Android

## Instalasi dan pembaruan

1. Buka [GitHub Releases](https://github.com/Ediputra07/pab-kelompok2/releases). Mulai build 6 ada tiga pilihan. Periksa ABI utama dengan `adb shell getprop ro.product.cpu.abilist` dan gunakan ABI pertama yang cocok. Versi 1.0.0 build 5 dan sebelumnya memakai satu APK universal.

   | ABI | Contoh perangkat |
   | --- | --- |
   | `arm64-v8a` | HP Android ARM 64-bit seperti Xiaomi 12T |
   | `armeabi-v7a` | Android ARM 32-bit |
   | `x86_64` | Emulator atau perangkat Intel/AMD 64-bit |

2. Unduh satu APK beserta berkas `.apk.sha256` dengan nama yang sama. Di Git Bash, sesuaikan versi dan ABI berikut dengan berkas yang diunduh.

   ```bash
   apk=MonDex-v1.0.1-arm64-v8a.apk
   sha256sum -c "$apk.sha256"
   ```

3. Pastikan hasilnya `OK`. Buka APK di Android dan ikuti petunjuk pemasangan. Untuk memperbarui, pasang APK bertanda tangan yang sama dengan nomor build lebih tinggi di atas aplikasi lama.
4. Buka Koleksi dan periksa kembali Favorit serta Dimiliki. Menghapus aplikasi akan menghapus data lokal.

Untuk menerima pemberitahuan di GitHub, pilih **Watch → Custom → Releases** di halaman repositori. Buka pemberitahuan dan pasang APK baru saat tersedia. Jika tanda tangan berbeda, periksa apakah instalasi lama berasal dari artefak pengujian.

### Verifikasi sertifikat

Jika Android menolak pembaruan, periksa APK dengan [apksigner](https://developer.android.com/tools/apksigner) dari Android SDK Build Tools di PATH. Jalankan di folder unduhan.

```bash
apksigner verify --print-certs "$apk"
```

Cocokkan nilai `Signer #1 certificate SHA-256 digest` dengan sidik jari sertifikat yang digunakan sejak beta 3 berikut.

```text
e556d5122764837d07f5408b7e564e2cd7cf676029ab2ad27fd7475762f747b8
```

SHA-256 berkas berubah setiap kali APK dibangun. Sidik jari sertifikat mengidentifikasi penandatangan APK dan tetap sama selama tim menggunakan kunci rilis yang sama.

## Patch aplikasi

Status Shorebird masih dalam evaluasi. GitHub Actions membangun APK dengan Flutter CI. Untuk menerima patch Dart, pengguna perlu memasang satu rilis awal yang dibangun dengan Shorebird dan ditandatangani dengan kunci MonDex. Perubahan kode Android native atau versi Flutter memerlukan APK baru.

Sebelum uji coba, tetapkan pemilik akun tim, periksa dukungan versi Flutter, dan siapkan autentikasi CI. Uji pembaruan di dua HP serta pastikan Koleksi tetap tersimpan setelah aplikasi dibuka kembali. [Panduan rilis APK](https://docs.shorebird.dev/code-push/release/) · [Integrasi GitHub](https://docs.shorebird.dev/code-push/ci/github/)

## Pemicu GitHub Actions

| Peristiwa | Hasil |
| --- | --- |
| PR ke `main` | [Flutter CI](../.github/workflows/flutter-ci.yml) memeriksa format, analisis, dan tes. Langkah `build-apk` dilewati. |
| Push ke `main` | CI membuat APK uji kecuali seluruh perubahan hanya menyentuh Markdown, `docs/` atau templat issue. Run terbaru dapat membatalkan run lama pada branch yang sama. |
| **Run workflow** pada Flutter CI | Menjalankan pemeriksaan dan build APK uji untuk ref yang dipilih. |
| Push tag `v*` | [Android Release](../.github/workflows/android-release.yml) memeriksa tag, memanggil Flutter CI, menandatangani APK, memverifikasi sertifikat dan manifest, lalu menerbitkan APK beserta SHA-256. |

Untuk APK uji, masuk ke [Flutter CI](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/flutter-ci.yml), pilih run yang berhasil, lalu ekstrak `apk-<SHA>`. Setiap APK uji `app-<ABI>-release.apk` memakai kunci debug dan tersedia 14 hari. Pilih satu APK sesuai ABI HP. Gunakan artefak dari commit yang sama dan pilih ABI sesuai masing-masing perangkat [QA](QA.md).

Ketiga APK dari tag yang sama memakai nomor build yang sama. Pengaturan `force-version-code-ignoring-abi=true` di Gradle mencegah penambahan nomor khusus ABI. Saat memperbarui, gunakan ABI yang cocok, sertifikat rilis yang sama, dan nomor build lebih besar.

## Menerbitkan versi

1. Periksa [rilis terbaru](https://github.com/Ediputra07/pab-kelompok2/releases/latest) dan naikkan versi serta nomor build di `pubspec.yaml` melalui PR. Contoh setelah `1.0.1+6` adalah `1.0.2+7`. Tunggu PR masuk ke `main` dan Flutter CI lulus untuk commit yang akan dirilis.
2. Di Git Bash, periksa commit dan versi. Gunakan SHA yang sama saat membuat tag.

   ```bash
   git fetch origin main --tags
   commit=$(git rev-parse origin/main)
   git log -1 --oneline "$commit"
   version=$(git show "$commit:pubspec.yaml" | awk '/^version: / {print $2}')
   tag="v${version%+*}"
   echo "Versi $version, tag $tag"
   git tag --list "$tag"
   ```

   Jika tag sudah ada, hentikan proses dan naikkan versi lewat PR. Jika versi, nomor build, dan commit sudah sesuai, jalankan di sesi yang sama.

   ```bash
   git tag -a "$tag" "$commit" -m "MonDex $tag" && git push origin "refs/tags/$tag"
   ```

3. Pantau [Android Release](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/android-release.yml). Tag `alpha`, `beta`, dan `rc` bernomor menghasilkan prarilis. Gunakan bentuk `v1.0.0` untuk versi stabil.
4. Cocokkan SHA commit, unduh kedua berkas, dan periksa checksum. Jika layanan gagal sementara, ulangi run tag yang sama setelah memeriksa status rilis. Jika perlu perubahan kode, naikkan versi dan buat tag baru. Pertahankan tag yang sudah terbit.

## Penandatanganan

Environment `android-release` membatasi akses ke tag `v*`. Pengelola menyimpan keystore dan kata sandi di GitHub Secrets serta sidik jari sertifikat di variabel environment. Pertahankan ID aplikasi dan kunci rilis. Simpan cadangan kunci di luar repositori.
