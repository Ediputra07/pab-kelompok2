#!/usr/bin/env bash
# Membuat label + issue awal (belum tergantung ide/API). Jalankan dari root repo: bash scripts/create_issues.sh
# Assignee diatur manual di GitHub (username anggota belum diketahui).
set -e

gh label create setup    --color 0e8a16 --description "Setup & infrastruktur" --force
gh label create ui       --color 1d76db --description "Tampilan / widget"     --force
gh label create feature  --color a2eeef --description "Fitur aplikasi"        --force
gh label create docs     --color fbca04 --description "Dokumentasi"           --force
gh label create blocked  --color d93f0b --description "Menunggu keputusan"    --force

gh issue create --label setup,blocked --title "[Edi] Pilih & tes API final" --body "- Kunci ide bersama kelompok
- Tes endpoint list, search, detail (curl/Postman), catat contoh respons di docs/API.md
- Update docs/CONTEXT.md

**Selesai jika:** ketiga endpoint terbukti jalan dan terdokumentasi."

gh issue create --label setup --title "[Edi] Struktur folder lib/ + lint" --body "- Buat folder models/, services/, providers/, screens/, widgets/, utils/ (lihat AGENTS.md)
- utils/constants.dart untuk base URL
- Pastikan flutter analyze bersih

**Selesai jika:** PR ter-merge ke dev, app masih bisa flutter run."

gh issue create --label setup --title "[Yoga] Kerangka navigasi 3 layar" --body "- Home (list), Detail, Bookmark sebagai layar placeholder
- BottomNavigationBar Home/Bookmark, Navigator.push ke Detail
- Hapus counter bawaan di main.dart

**Selesai jika:** bisa pindah antar layar di HP."

gh issue create --label ui --title "[Faisol] Tema + widget state (loading/error/empty)" --body "- ThemeData (warna utama, font, light mode)
- widgets/loading_view.dart, error_view.dart (dengan tombol Coba lagi + callback), empty_view.dart

**Selesai jika:** ketiga widget bisa dipakai ulang dan dicontohkan di salah satu layar."

gh issue create --label ui --title "[Dhani] Widget SearchBar dengan debounce" --body "- widgets/search_bar_field.dart: TextField + ikon clear
- Debounce ±400 ms sebelum memanggil callback onChanged
- Generik, belum terikat API

**Selesai jika:** callback hanya terpanggil setelah user berhenti mengetik."

gh issue create --label feature --title "[Revan] BookmarkProvider + shared_preferences" --body "- providers/bookmark_provider.dart (ChangeNotifier): add, remove, isBookmarked, list id
- Simpan/muat dari shared_preferences
- Daftarkan Provider di main.dart

**Selesai jika:** bookmark tetap ada setelah app ditutup lalu dibuka lagi."

gh issue create --label setup --title "[Semua] Onboarding: clone & flutter run di HP" --body "- Accept undangan collaborator
- Samakan versi: Flutter 3.47.8
- git clone, cd flutter_app, flutter pub get, flutter run
- Komentar di issue ini dengan screenshot app jalan di HP masing-masing

Checklist: - [ ] Dhani - [ ] Revan - [ ] Edi - [ ] Yoga - [ ] Faisol"

gh issue create --label docs --title "[Faisol] README: cara run, fitur, screenshot" --body "- Lengkapi README root: deskripsi app, fitur, cara menjalankan, screenshot
- Dikerjakan bertahap; final di minggu ke-3

**Selesai jika:** orang baru bisa menjalankan app hanya dari README."

echo "Selesai. Buka tab Issues untuk assign anggota."
