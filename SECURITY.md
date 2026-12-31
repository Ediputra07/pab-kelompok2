# Kebijakan keamanan MonDex

## Melaporkan kerentanan

Gunakan [**Report a vulnerability** di GitHub](https://github.com/Ediputra07/pab-kelompok2/security/advisories/new) untuk mengirim laporan privat kepada pengelola. Simpan detail kerentanan di laporan tersebut hingga tim siap memublikasikan perbaikan.

Sertakan informasi berikut sejauh tersedia.

- Versi aplikasi, nomor build, sumber APK, model HP, dan versi Android.
- Langkah reproduksi minimal dengan data uji, hasil yang diamati, serta dampaknya.
- Log atau tangkapan layar yang sudah dibersihkan dari identitas, token, kata sandi, dan berkas kunci.

Jika menemukan kredensial yang terekspos, cukup beri lokasi file dan SHA commit. Hentikan pengujian bila menyentuh data pengguna lain. Untuk masalah tampilan dan bug biasa, gunakan [formulir bug](https://github.com/Ediputra07/pab-kelompok2/issues/new?template=bug.yml).

## Versi yang ditangani

Laporkan masalah pada rilis stabil, prarilis Android di [GitHub Releases](https://github.com/Ediputra07/pab-kelompok2/releases), atau kode pada `main`. Untuk laporan dari versi lama, sertakan nomor build agar tim bisa membandingkannya dengan versi terbaru.

## Penanganan laporan

1. Pengelola meninjau dampak, mencoba mereproduksi masalah, dan menghubungi pelapor lewat laporan privat.
2. Tim menguji perbaikan bersama kasus regresi yang relevan. Jika masalah menyangkut kredensial, pengelola meninjau akses dan mengganti kredensial yang terdampak.
3. Setelah perbaikan tersedia, tim menyampaikan versi terdampak, versi perbaikan, serta langkah pembaruan kepada pelapor dan pengguna.

## Memeriksa APK

Gunakan APK dari rilis resmi dan cocokkan SHA-256 dengan berkas dari tag yang sama. Jika hasilnya berbeda, hentikan pemasangan dan unduh ulang. Laporkan ketidaksesuaian yang berulang secara privat beserta tautan rilis dan kedua nilai hash. [Panduan verifikasi sertifikat](docs/RELEASE.md#verifikasi-sertifikat)
