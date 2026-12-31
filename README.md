# MonDex

[![Flutter CI](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/flutter-ci.yml/badge.svg?branch=main)](https://github.com/Ediputra07/pab-kelompok2/actions/workflows/flutter-ci.yml) [![Lisensi MIT](https://img.shields.io/badge/Lisensi-MIT-1565C0)](LICENSE)

Ensiklopedia Pokémon untuk Android dalam bahasa Indonesia dan Inggris. Cari spesies berdasarkan nama atau nomor, lihat evolusinya, lalu simpan ke koleksi di HP.

**[Tonton demo di YouTube (4:52)](https://youtu.be/n1xL1RlcM2A)** · **[Unduh APK Android](https://github.com/Ediputra07/pab-kelompok2/releases)** · [Panduan instalasi](docs/RELEASE.md) · [Laporkan bug](https://github.com/Ediputra07/pab-kelompok2/issues/new?template=bug.yml)

## MonDex untuk Android

Pilih dua tipe untuk menemukan Pokémon seperti Charizard dengan Api + Terbang. Di Detail, ketik nama lawan untuk membandingkan gambar, tipe, dan statistik kedua Pokémon. Ganti bahasa langsung dari Beranda dan mainkan kuis siluet atau nomor.

Versi 1.0.0 memakai satu APK universal. Mulai build 6, pilih satu APK sesuai HP. Gunakan **arm64-v8a** untuk Xiaomi 12T, **armeabi-v7a** untuk ARM 32-bit, atau **x86_64** untuk emulator Intel/AMD. Unduh juga berkas `.sha256` pasangannya. [Perubahan sejak beta 3](https://github.com/Ediputra07/pab-kelompok2/compare/v1.0.0-beta.3...main) · [Bukti uji Android](https://github.com/Ediputra07/pab-kelompok2/issues/86) · [Uji pembaruan build 6](https://github.com/Ediputra07/pab-kelompok2/issues/97)

> [!NOTE]
> Untuk memperbarui aplikasi dari GitHub Releases, pasang APK baru di atas versi lama. Jika HP menggunakan APK debug, [periksa sertifikat](docs/RELEASE.md#verifikasi-sertifikat) sebelum mengganti aplikasi. Menghapus aplikasi akan menghapus Koleksi dan riwayat skor lokal.

## Tampilan aplikasi

| Beranda | Mondéx | Detail | Koleksi Saya | Kuis |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/beranda.png" width="185" alt="Beranda dengan jumlah Pokémon dimiliki, favorit, dan rekomendasi"> | <img src="docs/screenshots/daftar.png" width="185" alt="Pencarian, filter tipe, dan kartu spesies menurut nomor"> | <img src="docs/screenshots/detail.png" width="185" alt="Detail Pikachu dengan tipe Listrik, tombol suara, dan statistik"> | <img src="docs/screenshots/koleksi.png" width="185" alt="Progres dan grid Koleksi dengan pilihan Semua, Favorit, dan Dimiliki"> | <img src="docs/screenshots/kuis.jpeg" width="185" alt="Kuis Tebak Siluet setelah pemain menjawab soal pertama"> |

Empat gambar pertama berasal dari widget Flutter dengan data PokeAPI dan contoh koleksi lokal. Tangkapan layar Kuis memperlihatkan hasil setelah pemain memilih jawaban.

## Fitur

- **Beranda** menampilkan jumlah Pokémon yang dimiliki, favorit, rekomendasi, dan pintasan pencarian.
- **Mondéx** memuat 20 spesies per halaman. Coba `pika` atau `#025`, pilih hingga dua tipe dan satu generasi, lalu urutkan hasil berdasarkan nomor atau nama.
- **Detail** menampilkan ukuran, kemampuan, statistik, dan rantai evolusi. Ketuk **Putar Suara** untuk mendengar suara Pokémon atau buka **Panduan Tipe & Perbandingan** untuk memilih lawan.
- **Koleksi** menyimpan Favorit dan Dimiliki secara terpisah. Ketuk dua tipe untuk melihat Pokémon yang memiliki keduanya. Daftar tersimpan bisa dibuka tanpa internet. Data baru, gambar yang belum tersimpan, dan suara memerlukan koneksi.
- **Kuis** berisi 10 soal. Pilih Siluet atau Nomor dengan dua, empat, atau enam pilihan. Jawaban aktif setelah gambar muncul. Lima skor terakhir tersimpan di HP.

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
| Pengembangan | [Cara berkontribusi](CONTRIBUTING.md) · [Aturan agen](AGENTS.md) |
| Pengujian dan presentasi | [Checklist dua HP](docs/QA.md) · [Video demo](https://youtu.be/n1xL1RlcM2A) · [Naskah demo](docs/DEMO.md) |
| Distribusi Android | [Build, tanda tangan, dan pembaruan](docs/RELEASE.md) |

## Komunitas

Baca [panduan kontribusi](CONTRIBUTING.md) dan [kode etik](CODE_OF_CONDUCT.md) sebelum membuka PR. Untuk melaporkan kerentanan, gunakan [laporan privat](SECURITY.md). Kode asli tim tersedia dengan [lisensi MIT](LICENSE).

## Tim

Tugas akhir mata kuliah Pemrograman Aplikasi Bergerak, Kelompok 2, Sistem Informasi, Fakultas Teknik, Universitas Trunojoyo Madura.

| Nama | NIM (3 digit akhir) | Peran |
| --- | --- | --- |
| Edi Putra | `011` | Koordinasi teknis, data, dan CI |
| Dhani Kusuma Prasetyo | `079` | Desain UI/UX, tema, komponen, dan kuis |
| Mohammad Yoga Saputra | `090` | Navigasi, detail, dan suara |
| Ach Faisol | `091` | Beranda, daftar, pencarian, filter, dan gestur |
| Revan Novanda Anandita Yahya | `147` | Koleksi, pengujian, dokumentasi, dan video |

## Lisensi dan atribusi

Lisensi MIT mencakup kode asli tim. Dependensi dan aset pihak ketiga mengikuti lisensi masing-masing. Font Wix Madefor Display menggunakan [SIL Open Font License 1.1](assets/fonts/Wix_Madefor_Display/OFL.txt).

Data, gambar, dan suara berasal dari [PokeAPI](https://pokeapi.co/) dan [PokeAPI Sprites](https://github.com/PokeAPI/sprites). Pokémon dan nama terkait adalah merek dagang Nintendo, Game Freak, dan The Pokémon Company. MonDex merupakan proyek kuliah nonkomersial.
