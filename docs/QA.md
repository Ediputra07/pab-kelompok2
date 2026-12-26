# Uji penerimaan Android

[Issue #46](../../issues/46) · [Kriteria di PRD](PRD.md#kriteria-selesai)

**Status awal: belum diuji di HP.** Gunakan satu APK dari `main` yang sudah memuat #6 untuk kedua HP. Tes otomatis dan emulator dicatat terpisah dari hasil dua HP fisik.

## Persiapan

1. Buka **Actions → Flutter CI** di GitHub. Pilih run `main` yang hijau, unduh artefak `apk-<SHA>`, lalu ekstrak `app-release.apk`. Salin tautan run dan SHA commit ke tabel.
2. Pasang APK yang sama di kedua HP. Gunakan data uji, catat jumlah Dimiliki dan Favorit sebelum mulai. Jangan hapus data aplikasi saat menguji penyimpanan.
3. Aktifkan internet dan volume media untuk uji daring. Jalankan uji mode pesawat terakhir. Hindari nomor seri, akun pribadi dan notifikasi pribadi pada bukti uji.

| Catatan | HP A | HP B |
|---|---|---|
| Model dan versi Android | — | — |
| Tanggal dan penguji | — | — |
| Link CI dan SHA commit | — | — |
| Versi aplikasi + nomor build | — | — |
| Hasil akhir dan link bukti | — | — |

## Checklist fitur

Ganti tanda **—** dengan **Lulus**, **Gagal #nomor-bug**, atau **Terhalang** disertai alasannya. Jalankan setiap baris pada kedua HP. Mulai dari Beranda untuk menguji perubahan angka di akhir.

| ID | Langkah dan hasil yang diharapkan | HP A | HP B |
|---|---|:---:|:---:|
| F1 | Buka Mondéx dan gulir sampai melewati #100. Nomor bertambah berurutan, tanpa duplikat atau macet di #040. Kembali ke atas. | — | — |
| F2 | Cari `pika`, `25`, dan `#025` satu per satu. Pikachu muncul. Cari `zzzzzz` untuk memeriksa pesan kosong, lalu hapus pencarian. Daftar awal kembali. | — | — |
| F3 | Pilih Api lalu Air. Hasil mengikuti tipe aktif. Pilih Semua untuk kembali ke daftar awal. | — | — |
| F4 | Buka Detail Pikachu dari daftar. Periksa gambar, nomor, tipe, tinggi, berat, kemampuan, enam statistik, dan evolusi. Ketuk Raichu lalu kembali. | — | — |
| F5 | Ketuk Putar Suara di Detail. Suara terdengar dan tombol bisa dipakai lagi setelah selesai. Kembali saat suara diputar dan cek suara berhenti. | — | — |
| F6 | Pilih satu Pokémon baru di Detail lalu tandai Favorit dan Dimiliki. Satu kartu di Semua muncul juga di Favorit dan Dimiliki. Progres bertambah satu. Buka Detail dari Koleksi, hapus Favorit, lalu cek Dimiliki tetap ada. Tambahkan hingga tujuh Pokémon untuk memeriksa batas lama. | — | — |
| F7 | Periksa sapaan, rekomendasi dan pintasan cari. Bandingkan jumlah Dimiliki dan Favorit dengan Koleksi setelah perubahan. Buka Detail dari kartu rekomendasi dan kartu favorit. | — | — |
| F8 | Ketuk Mulai Kuis. Jawab 10 soal. Setiap siluet punya 4 pilihan dan terbuka setelah dipilih. Jawaban kedua pada soal yang sama tidak mengubah skor. Jumlah benar + salah = 10, akurasi = jumlah benar × 10%. Main Lagi mereset skor. | — | — |
| F9 | Di daftar, ketuk sekali untuk Detail. Ketuk dua kali untuk menambah atau menghapus Favorit. Tekan lama untuk mengubah Dimiliki. Periksa ikon setelah menggulir dan berganti tab. | — | — |
| F10 | Periksa keempat label tab, judul layar, tipe, statistik, dan pesan gagal. Contoh: Listrik, Kecepatan, Koleksi, Coba lagi. Nama Pokémon dan deskripsi spesies mengikuti pengecualian PRD. | — | — |
| Offline | Catat satu favorit dan satu spesies dimiliki. Tutup aplikasi sepenuhnya, aktifkan mode pesawat dan matikan Wi-Fi, lalu buka lagi. Koleksi lokal tetap terlihat meski total spesies gagal dimuat. Buka data baru, periksa pesan error, sambungkan internet, lalu ketuk Coba lagi. Data tampil tanpa duplikat. | — | — |

## Jika ada bug

Buat [issue Bug](../../issues/new?template=bug.yml) untuk setiap masalah yang berbeda. Cantumkan ID fitur, versi APK, perangkat, langkah mengulang, hasil yang diharapkan dan yang terjadi, serta bukti. Tautkan issue di kolom HP yang gagal. Setelah perbaikan masuk, catat SHA baru dan ulangi kasus terkait di kedua HP.

| Fitur / issue | Perangkat | SHA yang diuji ulang | Hasil dan bukti |
|---|---|---|---|
| — | — | — | — |

## Keputusan sebelum merekam

- [ ] Kedua kolom lulus untuk F1–F10 dan mode pesawat pada APK kandidat yang sama.
- [ ] Semua tab, tombol dan navigasi yang akan direkam bekerja. Bug yang menghambat demo sudah diuji ulang.
- [ ] Format, analisis, tes dan build APK lulus di `main`. Tim sudah mencatat versi APK untuk video #47.

Jika ketiganya terpenuhi, laporkan tautan checklist ke #46 dan lanjutkan rekaman. [Kembali ke README](../README.md).
