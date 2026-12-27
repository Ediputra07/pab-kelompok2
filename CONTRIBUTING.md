# Kontribusi

Semua anggota bekerja di branch repositori utama. Ikuti [petunjuk instalasi](README.md#menjalankan-aplikasi) dan pastikan `git remote get-url origin` mengarah ke `Ediputra07/pab-kelompok2`. Jika masih memakai fork, jalankan `git remote set-url origin https://github.com/Ediputra07/pab-kelompok2.git`.

Dengan mengirim kontribusi, ikuti [kode etik](CODE_OF_CONDUCT.md). Kirim hanya kode yang berhak kamu bagikan dengan [lisensi MIT](LICENSE). Catat sumber dan lisensi aset pihak ketiga di PR. Laporkan kerentanan lewat [jalur privat](SECURITY.md).

## Alur kerja

1. Pilih atau buat [issue](https://github.com/Ediputra07/pab-kelompok2/issues/new/choose). Isi PIC, area, dan kriteria selesai. Koordinasikan perubahan lintas pemilik sebelum mengedit.
2. Buat branch untuk satu tugas dari `main` terbaru.

   ```bash
   git fetch origin main
   git switch --no-track -c feature/pencarian origin/main
   ```

3. Uji perubahan dan periksa perbedaan file.

   ```bash
   dart format --output=none --set-exit-if-changed lib test
   flutter analyze
   flutter test
   git diff --check
   git status --short
   ```

4. Tambahkan hanya file terkait. Contoh untuk perubahan pencarian di layar daftar.

   ```bash
   git add lib/screens/pokemon_list_screen.dart
   git diff --cached
   git commit -m "feat: cari Pokémon berdasarkan nomor"
   git push -u origin feature/pencarian
   ```

5. Buka PR ke `main`. Cantumkan issue, perubahan dependensi, cara uji, dan gambar untuk perubahan UI. Gunakan `Closes #nomor` jika PR menyelesaikan seluruh issue.
6. Minta satu anggota lain meninjau PR. Gunakan **Update branch** jika tertinggal, tunggu `analyze-test` hijau, lalu **Squash and merge** setelah mendapat satu persetujuan.

Gunakan awalan `feat`, `fix`, `ui`, `docs`, `ci`, atau `chore` sesuai perubahan. Simpan kredensial dan data pribadi di luar repo.

## Kepemilikan file

| PIC | Area |
| --- | --- |
| Edi | `lib/models/`, `lib/services/`, `lib/utils/`, `pubspec.yaml`, `pubspec.lock`, CI, PRD, API, dan konteks proyek |
| Dhani | `lib/theme/`, `quiz_screen.dart`, komponen tipe, statistik, serta tampilan muat, kosong, dan gagal |
| Yoga | `lib/main.dart`, navigasi, `lib/screens/detail/` dan pemutaran suara |
| Faisol | `home_screen.dart`, `pokemon_list_screen.dart`, kartu, pencarian, dan filter di `lib/widgets/` |
| Revan | `lib/providers/`, `collection_screen.dart`, README, QA, dan demo |

Pemilik kode juga menangani tes terkait. Diskusikan paket baru dengan Edi dan perubahan navigasi dengan Yoga.

## Otomatisasi

- [Triase issue](.github/workflows/issue-triage.yml) membaca PIC dan area dari formulir. [Otomatisasi PR](.github/workflows/pr-automation.yml) memasang label dan menugaskan penulis saat PR anggota dibuka.
- [Dependabot](.github/dependabot.yml) memeriksa paket Dart setiap Senin pukul 08.00 WIB dan GitHub Actions pukul 08.30 WIB. Job `assign-author` hanya menugaskan anggota yang membuka PR. Pemeriksaan label dan Flutter CI tetap berjalan untuk PR bot. Periksa perubahan versi mayor dan hasil tes sebelum menyetujui PR.
- [Flutter CI](.github/workflows/flutter-ci.yml) memeriksa format, analisis, dan tes pada PR. Lihat [panduan rilis](docs/RELEASE.md) untuk build APK dan tag.

## Jika ada kendala

| Gejala | Tindakan |
| --- | --- |
| HP belum muncul | Cek `flutter doctor`, izin USB debugging, kabel data, dan `flutter devices`. |
| Format gagal | Jalankan `dart format lib test`, periksa diff, lalu kirim file terkait. |
| Tes gagal | Buka langkah yang gagal di Actions, lalu jalankan `flutter test test/nama_test.dart` sesuai log. |
| Branch tertinggal atau konflik | Ambil `origin/main` terbaru, gabungkan ke branch kerja, lalu selesaikan konflik bersama pemilik file dan ulangi tes. |
