# PRD — MonDex

_Versi 2.1 · 23 Desember 2026 · Kelompok 2 PAB_

Versi 2.0 mengikuti desain Figma tim ([Project Pokemon](https://www.figma.com/design/e2HM4VpDNIsOEoYsdKGNh3/Project-Pokemon)). Perubahan dari 1.0: navigasi 4 tab, Tim Saya (maks 6) diganti Koleksi (Favorit + Dimiliki), tambah Beranda, Quiz, dan gestur kartu. Tenggat pengumpulan 30 Desember 2026.

Perubahan 2.1: filter tipe di F3 cukup satu tipe (multi-tipe dipindah ke O2), tambah O5 dua bahasa, label tab berbahasa Indonesia.

## Ringkasan

MonDex adalah ensiklopedia Pokémon berbahasa Indonesia untuk Android. Pengguna bisa menjelajahi semua spesies, mencari berdasarkan nama atau nomor, melihat detail lengkap, mendengar suaranya, menyimpan koleksi dan favorit di HP, serta menguji pengetahuan lewat quiz.

Data diambil dari [PokeAPI](https://pokeapi.co/docs/v2) (API publik, tanpa API key).

## Tujuan

1. Memenuhi syarat tugas: aplikasi mobile yang mengakses API publik, menampilkan data dalam bentuk list, dengan pencarian dan halaman detail.
2. Menunjukkan materi kuliah (event handling, state, navigasi, penyimpanan lokal) dalam aplikasi nyata.
3. Teruji di HP Android dan dikumpulkan paling lambat 30 Desember 2026 (target 29 Desember).

## Pengguna

Penggemar Pokémon berbahasa Indonesia, terutama pelajar dan mahasiswa, yang ingin mencari informasi Pokémon dengan cepat dari HP.

## Fitur

### Wajib (syarat tugas)

| ID | Fitur | Keterangan | PIC |
|---|---|---|---|
| F1 | List Pokémon (tab Mondéx) | Grid semua spesies, urut nomor, pagination otomatis (infinite scroll) 20 per halaman | Faisol |
| F2 | Pencarian | Sebagian nama (`pika`) atau nomor (`25`, `#025`) | Faisol |
| F3 | Filter tipe | Satu tipe lewat chip, misalnya Api | Faisol |
| F4 | Detail | Tab About (deskripsi, tinggi, berat, kemampuan), Stats, Evolution | Yoga |

### Pembeda

| ID | Fitur | Keterangan | PIC |
|---|---|---|---|
| F5 | Suara Pokémon | Tombol putar suara (cry) di layar Detail | Yoga |
| F6 | Koleksi Saya | Dua status: **Dimiliki** (tombol "Tambahkan ke Koleksi") dan **Favorit** (ikon hati). Tab Semua/Favorit/Dimiliki, kartu progres (jumlah dimiliki dari total spesies). Tanpa batas jumlah, disimpan offline | Revan |
| F7 | Beranda | Sapaan, pintasan pencarian, statistik (total dimiliki, jumlah favorit), daftar favorit, rekomendasi Pokémon | Faisol |
| F8 | Quiz Tebak Siluet | 10 soal: siluet artwork, 4 pilihan nama, skor dan layar hasil | Dhani |
| F9 | Gestur kartu | Ketuk: buka Detail. Ketuk dua kali: tandai/hapus Favorit. Tekan lama: tambah/hapus dari Koleksi | Faisol |
| F10 | Bahasa Indonesia | Semua label, nama tipe, nama stats, dan pesan error | Semua |

### Opsional (hanya setelah F1–F10 selesai dan lolos QA)

| ID | Fitur | Keterangan |
|---|---|---|
| O1 | Battle Guide | Kecocokan tipe (kuat/lemah/tahan) dan Bandingkan dua Pokémon |
| O2 | Filter lanjutan | Bottom sheet: beberapa tipe sekaligus, generasi (rentang nomor), dan urutan (Radio: nomor naik/turun, nama A–Z) |
| O3 | Quiz tambahan | Mode Tebak Tipe/Statistik, tingkat kesulitan, riwayat skor |
| O4 | Splash screen | Logo MonDex saat aplikasi dibuka |
| O5 | Dua bahasa | Pilihan bahasa Indonesia/Inggris untuk label aplikasi. Dikerjakan paling belakang |

## Di luar cakupan

- Login, akun pengguna, dan sinkronisasi antarperangkat.
- Data jurus (moves), item, lokasi, dan game.
- Varian/form (Mega, Alola, Gigantamax). Yang ditampilkan hanya bentuk standar tiap spesies.
- Versi iOS (tidak diuji, walau kode Flutter mendukungnya).
- Deskripsi Pokémon dalam bahasa Indonesia. PokeAPI tidak menyediakannya, jadi deskripsi tetap berbahasa Inggris.

## Layar

Navigasi: bottom navigation 4 tab berlabel bahasa Indonesia (Beranda, Mondéx, Koleksi, Kuis). Detail dibuka dari kartu di Beranda, Mondéx, Koleksi, dan Evolusi.

1. **Beranda:** F7.
2. **Mondéx:** search bar, chip tipe, tombol filter (bottom sheet), grid kartu.
3. **Detail:** gambar besar, nomor, nama, chip tipe, ikon hati, tombol suara, tab About/Stats/Evolution, tombol "Tambahkan ke Koleksi".
4. **Koleksi (Koleksi Saya):** kartu progres, tab Semua/Favorit/Dimiliki, grid kartu, state kosong.
5. **Kuis:** layar mulai, layar soal, layar hasil.

## Kebutuhan non-fungsional

- Setiap layar yang memanggil API menampilkan loading, error (dengan tombol Coba lagi), dan data kosong.
- Gambar disimpan di cache agar scroll tetap lancar.
- Respons API disimpan di memori selama aplikasi berjalan, sesuai permintaan fair use PokeAPI.
- Atribusi: "Data dari PokeAPI" dicantumkan di aplikasi. Pokémon adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company; MonDex adalah proyek kuliah tanpa tujuan komersial.

## Kriteria selesai

- [ ] F1–F10 berjalan di minimal dua HP Android berbeda.
- [ ] Tidak ada tab atau tombol yang belum berfungsi di versi yang direkam.
- [ ] CI hijau di `main` dan APK terbentuk otomatis.
- [ ] Checklist uji di `docs/QA.md` lulus.
- [ ] Video demo ≤ 5 menit menunjukkan F1–F9.
- [ ] Semua issue fitur ditutup lewat PR yang lolos CI.

## Jadwal

| Tanggal | Target |
|---|---|
| 14–22 Des | Lapisan data, navigasi 4 tab, list + pencarian + filter |
| 23–26 Des | F4–F10 selesai |
| 27–28 Des | Polish, QA di HP, opsional jika sempat, APK |
| 29 Des | Video demo, README final, pengumpulan |
| 30 Des | Cadangan (batas akhir Google Classroom) |
