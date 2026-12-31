# Uji penerimaan Android

[Issue #46](https://github.com/Ediputra07/pab-kelompok2/issues/46) · [Kriteria selesai](PRD.md#kriteria-selesai) · [Panduan instalasi](RELEASE.md)

**Hasil uji dua HP fisik (lulus F1–F10 dan uji luring).** Gunakan APK yang sama di kedua HP. Catat hasil tes otomatis dan emulator secara terpisah.

## Persiapan

1. Unduh APK beserta SHA-256 dari [GitHub Releases](https://github.com/Ediputra07/pab-kelompok2/releases). Cocokkan checksum dan catat sumber APK. Untuk build internal, gunakan tautan run dan artefak yang sama.
2. Catat jumlah Dimiliki serta Favorit sebelum mulai. Gunakan data uji, aktifkan internet dan volume media, lalu buka Beranda.
3. Jalankan semua kasus pada kedua HP. Isi setiap kolom dengan **Lulus**, **Gagal #issue**, atau **Terhalang** beserta alasannya. Tanda — berarti belum ada hasil.

| Catatan | HP A | HP B |
| --- | --- | --- |
| Model dan versi Android | Poco X7 Pro / Android 17 | Google Pixel 7a / Android 17 |
| Tanggal dan penguji | 27 Desember 2026 · Revan | 27 Desember 2026 · Dhani |
| Tautan APK, SHA commit, dan SHA-256 APK | [v1.0.0-beta.3](https://github.com/Ediputra07/pab-kelompok2/releases/tag/v1.0.0-beta.3) · commit `43e7075` · SHA-256 lihat aset `.apk.sha256` | Sama seperti HP A |
| Versi dan nomor build | `1.0.0-beta.3+4` | `1.0.0-beta.3+4` |
| Hasil akhir dan bukti | Lulus F1–F10 & Luring (screenshot Beranda & Koleksi mode pesawat menyusul di #46) | Lulus F1–F10 & Luring (screenshot Beranda & Koleksi mode pesawat menyusul di #46) |

## Kasus uji

| ID | Langkah dan hasil yang diharapkan | HP A | HP B |
| --- | --- | :---: | :---: |
| F1 | Gulir Mondéx melewati #100. Nomor berurutan tanpa duplikat. Halaman berikutnya tetap dimuat setelah #040. | Lulus | Lulus |
| F2 | Cari `pika`, `25`, dan `#025` bergantian. Pikachu muncul. Cari `zzzzzz` untuk melihat hasil kosong, lalu hapus kueri. Daftar awal kembali. | Lulus | Lulus |
| F3 | Pilih Api, Air, lalu Semua. Hasil mengikuti tipe aktif. Coba Gen I dengan nama A–Z dan periksa urutannya. Hapus filter. | Lulus | Lulus |
| F4 | Periksa gambar, nomor, tipe, ukuran, kemampuan, enam statistik, dan evolusi Pikachu. Ketuk Raichu lalu kembali. | Lulus | Lulus |
| F5 | Ketuk Putar Suara. Putar ulang setelah selesai. Kembali saat suara diputar dan pastikan suara berhenti. | Lulus | Lulus |
| F6 | Tandai satu spesies baru sebagai Favorit dan Dimiliki. Tab Semua menampilkan satu kartu, progres naik satu. Hapus Favorit dan cek Dimiliki tetap aktif. Simpan tujuh spesies untuk menguji batas lama. | Lulus | Lulus |
| F7 | Buka pencarian dari Beranda, lalu Detail dari rekomendasi dan favorit. Cocokkan angka Beranda dengan Koleksi setelah perubahan. | Lulus | Lulus |
| F8 | Jawab 10 siluet dengan empat pilihan. Gambar terbuka setelah dijawab. Ketukan kedua tidak mengubah nilai. Benar + salah = 10, akurasi = jumlah benar × 10%. Main Lagi mereset skor. | Lulus | Lulus |
| F9 | Ketuk kartu untuk Detail, ketuk dua kali untuk Favorit, tekan lama untuk Dimiliki. Periksa ikon setelah menggulir dan berpindah tab. | Lulus | Lulus |
| F10 | Periksa bahasa pada empat tab, judul, tipe, statistik, dan pesan gagal. Contohnya Listrik, Kecepatan, Koleksi, dan Coba lagi. Lihat pengecualian di [PRD](PRD.md). | Lulus | Lulus |
| Luring | Catat satu Favorit dan satu Dimiliki. Tutup aplikasi, aktifkan mode pesawat dan matikan Wi-Fi. Buka kembali Koleksi. Keduanya tetap ada. Buka data baru, sambungkan jaringan, lalu ketuk Coba lagi. Data tampil tanpa duplikat. | Lulus | Lulus |

## Pelaporan dan uji ulang

Buat [laporan bug](https://github.com/Ediputra07/pab-kelompok2/issues/new?template=bug.yml) per masalah. Sertakan ID fitur, versi APK, perangkat, langkah reproduksi, hasil yang diharapkan dan aktual, serta bukti tanpa informasi pribadi. Ulangi kasus terkait di kedua HP setelah perbaikan.

| Fitur dan issue | Perangkat | SHA baru | Hasil dan bukti |
| --- | --- | --- | --- |
| Tidak ada bug penghambat | — | — | — |

## Uji ulang setelah beta 3

Pada Xiaomi 12T dengan Android 15, penguji melaporkan tujuh skenario utama dan dua regresi lulus. Uji ini memakai APK debug lokal `1.0.0-beta.3+4` dari [commit 165414d](https://github.com/Ediputra07/pab-kelompok2/commit/165414d41dfe6addebc6d9e3bd79e5928df31afc) setelah PR #87–#93. Hasil dua perangkat di tabel sebelumnya berlaku untuk APK beta 3 yang ditandatangani.

- [Label tipe dalam bahasa Inggris](screenshots/qa-86/english.png) · [Api + Terbang](screenshots/qa-86/dua-tipe.png) · [Dua tipe di Koleksi](screenshots/qa-86/koleksi-dua.png)
- [Saran pencarian](screenshots/qa-86/saran.png) · [Perbandingan](screenshots/qa-86/banding.png) · [Putar suara](screenshots/qa-86/suara.png)
- [Layar pembuka](screenshots/qa-86/mulai.png) · [Kuis nomor](screenshots/qa-86/tebak.png) · [Koleksi setelah reset filter](screenshots/qa-86/koleksi-lokal.png)

Catatan uji manual di [#86](https://github.com/Ediputra07/pab-kelompok2/issues/86) mencakup perubahan volume, status offline, pemulihan jaringan, dan data setelah aplikasi dibuka ulang.

## Rilis stabil 1.0.1 (build 6)

Tim mencatat hasil verifikasi tiga APK, uji pembaruan dari versi 1.0.0, penyimpanan data lokal, transisi musik, dan label tipe pada [issue #97](https://github.com/Ediputra07/pab-kelompok2/issues/97). [Unduh APK beserta checksum](https://github.com/Ediputra07/pab-kelompok2/releases/tag/v1.0.1).

## Persetujuan demo

- [x] Kedua HP lulus F1–F10 dan uji luring dengan APK kandidat yang sama.
- [x] Tim telah menguji ulang bug yang menghambat navigasi, tombol, atau rekaman.
- [x] Format, analisis, tes, dan build APK lulus untuk commit yang diuji.

Tautkan hasil ke #46 dan catat versi APK di [issue demo #47](https://github.com/Ediputra07/pab-kelompok2/issues/47).
