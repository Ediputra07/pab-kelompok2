# MonDex

Ensiklopedia Pokémon untuk Android dengan antarmuka berbahasa Indonesia. Cari spesies berdasarkan nama atau nomor, lihat evolusinya, lalu simpan ke koleksi di HP.

[Unduh APK Android · beta 2](https://github.com/Ediputra07/pab-kelompok2/releases/download/v1.0.0-beta.2/MonDex-v1.0.0-beta.2.apk) · [Semua rilis](https://github.com/Ediputra07/pab-kelompok2/releases) · [Panduan instalasi](docs/RELEASE.md) · [Uji perangkat](docs/QA.md) · [Panduan demo](docs/DEMO.md)

## Tampilan aplikasi

| Beranda | Mondéx | Detail | Koleksi Saya |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/beranda.png" width="220" alt="Beranda dengan jumlah Pokémon dimiliki, favorit, dan rekomendasi"> | <img src="docs/screenshots/daftar.png" width="220" alt="Pencarian, filter tipe, dan kartu spesies menurut nomor"> | <img src="docs/screenshots/detail.png" width="220" alt="Detail Pikachu dengan tipe Listrik, tombol suara, dan statistik"> | <img src="docs/screenshots/koleksi.png" width="220" alt="Progres dan grid Koleksi dengan pilihan Semua, Favorit, dan Dimiliki"> |

Tangkapan layar widget Flutter (412 × 912) menggunakan data PokeAPI dan contoh koleksi lokal.

## Fitur

- **Beranda** menampilkan jumlah Pokémon yang dimiliki, favorit, rekomendasi, dan pintasan pencarian.
- **Mondéx** memuat 20 spesies per halaman. Coba `pika` atau `#025`, pilih tipe dan generasi, lalu urutkan hasil berdasarkan nomor atau nama.
- **Detail** menampilkan ukuran, kemampuan, statistik, dan rantai evolusi. Ketuk **Putar Suara** untuk mendengar suara Pokémon.
- **Koleksi** menyimpan Favorit dan Dimiliki secara terpisah. Daftar tersimpan bisa dibuka tanpa internet. Data baru, gambar yang belum tersimpan, dan suara memerlukan koneksi.
- **Kuis** menampilkan 10 siluet dengan empat pilihan per soal. Lihat skor dan akurasi setelah soal terakhir.

Ketuk kartu untuk membuka detail, ketuk dua kali untuk mengubah Favorit, atau tekan lama untuk mengubah status Dimiliki.

## Menjalankan aplikasi

Siapkan Flutter 3.47.8, Android SDK, dan emulator atau HP dengan USB debugging aktif. Aplikasi mengakses PokeAPI tanpa kunci API.

```bash
git clone https://github.com/Ediputra07/pab-kelompok2.git
cd pab-kelompok2
flutter doctor
flutter pub get
flutter devices
flutter run
```

## Dokumentasi

| Kebutuhan | Panduan |
| --- | --- |
| Fitur dan kriteria penerimaan | [PRD](docs/PRD.md) |
| Arsitektur dan sumber data | [Konteks proyek](docs/CONTEXT.md) · [PokeAPI](docs/API.md) |
| Pengembangan | [Kontribusi](CONTRIBUTING.md) · [Aturan agen](AGENTS.md) |
| Distribusi Android | [Build, tanda tangan, dan pembaruan](docs/RELEASE.md) |

## Tim

Tugas akhir mata kuliah Pemrograman Aplikasi Bergerak, Kelompok 2, Sistem Informasi, Fakultas Teknik, Universitas Trunojoyo Madura.

| Nama | Peran |
| --- | --- |
| Edi Putra | Koordinasi teknis, data, dan CI |
| Dhani Kusuma Prasetyo | Desain UI/UX, tema, komponen, dan kuis |
| Mohammad Yoga Saputra | Navigasi, detail, dan suara |
| Ach Faisol | Beranda, daftar, pencarian, filter, dan gestur |
| Revan Novanda Anandita Yahya | Koleksi, pengujian, dokumentasi, dan video |

## Atribusi

Data, gambar, dan suara berasal dari [PokeAPI](https://pokeapi.co/) dan [PokeAPI Sprites](https://github.com/PokeAPI/sprites). Pokémon dan nama terkait adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company. MonDex merupakan proyek kuliah nonkomersial.
