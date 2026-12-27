# Spesifikasi produk MonDex

**PRD 2.1** · Android · [Desain Figma](https://www.figma.com/design/e2HM4VpDNIsOEoYsdKGNh3/Project-Pokemon)

Pelajar dan penggemar Pokémon dapat menemukan spesies, memeriksa detail, dan menyimpan koleksi pribadi di HP. Tugas kuliah mewajibkan daftar, pencarian, dan detail dari API publik. MonDex menggunakan [PokeAPI](API.md).

## Kriteria fitur

| ID | Fitur | Pengguna dapat | PIC |
| --- | --- | --- | --- |
| F1 | Daftar | Menggulir spesies menurut nomor, 20 per halaman, tanpa duplikat. | Faisol |
| F2 | Pencarian | Menemukan Pikachu lewat `pika`, `25`, atau `#025` dan menghapus pencarian. | Faisol |
| F3 | Tipe | Ketuk hingga dua tipe di Mondéx atau Koleksi. Hasil harus memiliki semua tipe terpilih. Ketuk ulang untuk melepas satu tipe atau pilih Semua untuk mereset. | Faisol |
| F4 | Detail | Melihat ukuran, kemampuan, statistik dasar, dan evolusi dari kartu spesies. | Yoga |
| F5 | Suara | Memutar suara yang tersedia dari Detail. | Yoga |
| F6 | Koleksi | Mengubah Favorit dan Dimiliki secara terpisah, melihat progres Dimiliki, dan membuka koleksi setelah aplikasi ditutup tanpa jaringan. | Revan |
| F7 | Beranda | Membuka pencarian, favorit, dan rekomendasi serta melihat jumlah yang sesuai dengan Koleksi. | Faisol |
| F8 | Kuis | Menebak 10 siluet dengan empat pilihan per soal, melihat hasil, dan mengulang kuis. | Dhani |
| F9 | Gestur | Mengetuk kartu untuk Detail, mengetuk dua kali untuk Favorit, atau menekan lama untuk Dimiliki. | Faisol |
| F10 | Bahasa | Menavigasi Beranda, Mondéx, Koleksi, dan Kuis dengan label, tipe, statistik, dan pesan kesalahan dalam bahasa Indonesia. | Tim |

F1–F4 mencakup syarat tugas. Tim menguji seluruh F1–F10 sebelum pengumpulan. Nama Pokémon dan teks deskripsi berbahasa Inggris mengikuti data sumber.

## Batasan

- Setiap layar jaringan menampilkan proses muat, hasil kosong, serta cara mencoba lagi saat gagal. Aplikasi menyimpan respons dalam memori dan menggunakan cache gambar.
- Koleksi tersimpan di perangkat. Lingkup tugas tidak mencakup akun, sinkronisasi, jurus, item, lokasi, varian regional, atau pengujian iOS.
- Tampilkan atribusi PokeAPI di aplikasi. Gunakan data contoh untuk bukti uji dan demo.

## Fitur opsional

| ID | Lingkup |
| --- | --- |
| O1 | [Battle Guide dan perbandingan dua Pokémon](https://github.com/Ediputra07/pab-kelompok2/issues/28) |
| O2 | Filter generasi dan urutan nomor atau nama di Mondéx. Pilihan tipe ketiga di baris pintasan menggantikan tipe yang dipilih pertama. |
| O3 | Mode kuis tambahan, tingkat kesulitan, dan riwayat skor |
| O4 | Layar pembuka berlogo MonDex |
| O5 | Pilihan bahasa Indonesia dan Inggris, prioritas terakhir |

Utamakan pengujian F1–F10 sebelum melanjutkan fitur opsional.

## Kriteria selesai

- [ ] Satu APK lulus [uji dua HP Android](QA.md) untuk F1–F10, termasuk akses Koleksi saat luring.
- [ ] Semua tombol dan tab pada versi demo bekerja. Tim sudah menguji ulang perbaikan bug.
- [ ] PR fitur sudah digabung, issue terkait ditutup, dan CI berhasil membuat APK dari commit yang diuji.
- [ ] [Video demo](DEMO.md) berdurasi maksimal lima menit memperlihatkan F1–F9.
- [ ] Tautan repositori dan video YouTube tidak publik dapat diakses dari Google Classroom.

## Jadwal Desember 2026

| Tanggal | Target |
| --- | --- |
| 14–22 | Data, navigasi, daftar, pencarian, dan filter |
| 23–26 | Integrasi F4–F10 |
| 27–28 | Uji perangkat dan perbaikan APK |
| 29 | Rekam demo, lengkapi README, dan kumpulkan |
| 30 | Tenggat Google Classroom |
