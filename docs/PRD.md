# PRD — MonDex

_Versi 1.0 · 14 Desember 2026 · Kelompok 2 PAB_

## Ringkasan

MonDex adalah ensiklopedia Pokémon berbahasa Indonesia untuk Android. Pengguna bisa menjelajahi semua spesies Pokémon, mencarinya berdasarkan nama atau nomor, melihat detail lengkap, mendengar suaranya, dan menyusun tim berisi enam Pokémon favorit yang tersimpan di HP.

Data diambil dari [PokeAPI](https://pokeapi.co/docs/v2) (API publik, tanpa API key).

## Tujuan

1. Memenuhi syarat tugas akhir: aplikasi mobile yang mengakses API publik, menampilkan data dalam bentuk list, dengan fitur pencarian dan halaman detail.
2. Membedakan MonDex dari Pokédex tutorial biasa lewat antarmuka berbahasa Indonesia, suara Pokémon, dan fitur Tim Saya.
3. Selesai, teruji di HP Android, dan siap didemokan paling lambat 28 Desember 2026.

## Pengguna

Penggemar Pokémon berbahasa Indonesia, terutama pelajar dan mahasiswa, yang ingin mencari informasi Pokémon dengan cepat dari HP.

## Fitur

### Wajib (syarat tugas)

| ID | Fitur | Keterangan | PIC |
|---|---|---|---|
| F1 | List Pokémon | Grid semua spesies, urut nomor, infinite scroll 20 per halaman | Faisol |
| F2 | Pencarian | Berdasarkan sebagian nama (`pika`) atau nomor (`25`, `#025`) | Faisol |
| F3 | Filter tipe | Menampilkan Pokémon dengan tipe tertentu, misalnya Api | Faisol |
| F4 | Detail | Tab Info (deskripsi, kategori, tinggi, berat, kemampuan), Stats, dan Evolusi | Yoga |

### Pembeda

| ID | Fitur | Keterangan | PIC |
|---|---|---|---|
| F5 | Suara Pokémon | Tombol putar suara (cry) di layar detail | Yoga |
| F6 | Tim Saya | Maksimal 6 Pokémon, disimpan offline, tetap ada setelah aplikasi dibuka ulang | Revan |
| F7 | Bahasa Indonesia | Semua label, nama tipe, nama stats, dan pesan error dalam bahasa Indonesia | Semua |

### Bonus (hanya jika F1–F7 selesai sebelum 22 Desember)

| ID | Fitur | Keterangan |
|---|---|---|
| B1 | Bandingkan | Stats dua Pokémon berdampingan dalam bentuk bar |

## Di luar cakupan

- Login, akun pengguna, dan sinkronisasi antarperangkat.
- Data jurus (moves), item, lokasi, dan game.
- Varian/form (Mega, Alola, Gigantamax). Yang ditampilkan hanya bentuk standar tiap spesies.
- Versi iOS (tidak diuji, walau kode Flutter mendukungnya).
- Deskripsi Pokémon dalam bahasa Indonesia. PokeAPI tidak menyediakannya, jadi deskripsi tetap berbahasa Inggris.

## Layar

1. **Beranda (List):** search bar, chip filter tipe, grid kartu Pokémon (gambar, nomor, nama).
2. **Detail:** gambar besar, nomor, nama, chip tipe, tombol suara, tombol tambah ke Tim Saya, tiga tab (Info, Stats, Evolusi).
3. **Tim Saya:** daftar hingga 6 Pokémon, tap membuka detail, geser untuk menghapus.

Navigasi: bottom navigation (Beranda, Tim Saya); Detail dibuka dari list, hasil pencarian, evolusi, dan Tim Saya.

## Kebutuhan non-fungsional

- Setiap layar yang memanggil API menampilkan status loading, error (dengan tombol Coba lagi), dan data kosong.
- Gambar disimpan di cache agar scroll tetap lancar.
- Respons API disimpan di memori selama aplikasi berjalan, sesuai permintaan fair use PokeAPI.
- Atribusi: "Data dari PokeAPI" dicantumkan di aplikasi. Pokémon adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company; MonDex adalah proyek kuliah tanpa tujuan komersial.

## Kriteria selesai

- [ ] F1–F7 berjalan di minimal dua HP Android berbeda.
- [ ] CI hijau di `main` dan APK terbentuk otomatis.
- [ ] Checklist uji di `docs/QA.md` lulus.
- [ ] Video demo ≤ 5 menit menunjukkan F1–F6.
- [ ] Semua issue fitur ditutup lewat PR yang lolos CI.

## Jadwal

| Tanggal | Target |
|---|---|
| 14–16 Des | Lapisan data, kerangka navigasi, tema dan komponen |
| 17–22 Des | F1–F7 selesai |
| 23–26 Des | Polish, uji di HP, build APK |
| 27–28 Des | Video demo, README final, pengumpulan |
