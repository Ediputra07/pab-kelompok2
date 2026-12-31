import 'package:flutter/material.dart';

class LanguageScope extends InheritedWidget {
  const LanguageScope({
    super.key,
    required this.code,
    required this.onChange,
    required super.child,
  });

  final String code;
  final ValueChanged<String> onChange;

  @override
  bool updateShouldNotify(LanguageScope oldWidget) => code != oldWidget.code;
}

extension AppLanguage on BuildContext {
  LanguageScope? get language =>
      dependOnInheritedWidgetOfExactType<LanguageScope>();
  bool get inEnglish => language?.code == 'en';

  String tr(String source, String english) => inEnglish ? english : source;

  String label(String value) {
    if (!inEnglish) return value;
    if (value.startsWith('Server error (')) {
      return value.replaceFirst('Coba lagi.', 'Try again.');
    }
    return _english[value] ?? value;
  }
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.language;
    if (settings == null) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: context.tr('Bahasa aplikasi', 'App language'),
      icon: const Icon(Icons.language),
      initialValue: settings.code,
      onSelected: settings.onChange,
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }
}

/// Terjemahan antarmuka dan pesan kesalahan. Nama spesies mengikuti PokeAPI.
const _english = <String, String>{
  'Air': 'Water',
  'Akurasi': 'Accuracy',
  'Api': 'Fire',
  'Baja': 'Steel',
  'Batal': 'Cancel',
  'Batu': 'Rock',
  'Belum ada data Pokémon yang tersedia saat ini.':
      'No Pokémon data is available right now.',
  'Belum ada favorit. Ketuk dua kali kartu untuk menambahkan favorit.':
      'No favorites yet. Double tap a card to add a favorite.',
  'Belum ada Pokémon favorit. Tambahkan dari halaman detail!':
      'No favorites yet. Add one from the details screen.',
  'Belum ada Pokémon yang dimiliki. Tekan lama kartu untuk menambahkannya.':
      'No Pokémon owned yet. Long press a card to add one.',
  'Belum ada rekomendasi.': 'No recommendations yet.',
  'Benar': 'Correct',
  'Beranda': 'Home',
  'Berat': 'Weight',
  'Cari nama atau nomor (#025)...': 'Search by name or number (#025)...',
  'Cari Pokémon di Mondex': 'Search Pokémon in Mondex',
  'Cari Pokémon...': 'Search Pokémon...',
  'Cari: ': 'Search: ',
  'Coba kata kunci lain atau ubah filter yang dipilih.':
      'Try another keyword or change your filters.',
  'Coba lagi': 'Try again',
  'Coba Lagi': 'Try Again',
  'Data dari PokeAPI': 'Data from PokeAPI',
  'Data dari PokeAPI\n': 'Data from PokeAPI\n',
  'Data detail Pokémon tidak tersedia.': 'Pokémon details are unavailable.',
  'Data Pokémon tidak ditemukan.': 'Pokémon not found.',
  'Data rantai evolusi tidak tersedia untuk Pokémon ini.':
      'No evolution data for this Pokémon.',
  'Data statistik tidak tersedia.': 'Stats are unavailable.',
  'Data tidak ditemukan.': 'No results.',
  'Deskripsi untuk Pokémon ini belum tersedia.':
      'No description available for this Pokémon.',
  'Dihapus dari Favorit': 'Removed from Favorites',
  'Dihapus dari Koleksi': 'Removed from Collection',
  'Dimiliki': 'Owned',
  'Ditambahkan ke Favorit': 'Added to Favorites',
  'Ditambahkan ke Koleksi': 'Added to Collection',
  'Es': 'Ice',
  'Evolusi': 'Evolution',
  'Favorit': 'Favorites',
  'Favorit Saya': 'My Favorites',
  'Filter & Urutkan': 'Filter & Sort',
  'Gagal memuat daftar Pokémon.': 'Could not load Pokémon.',
  'Gagal Memuat Data': 'Unable to Load Data',
  'Gagal memuat data Pokémon untuk kuis.': 'Could not load quiz data.',
  'Gagal memuat detail Pokémon. Coba lagi.':
      'Could not load Pokémon details. Try again.',
  'Gagal memuat halaman berikutnya.': 'Could not load the next page.',
  'Gagal terhubung ke server. Coba lagi.':
      'Could not connect to the server. Try again.',
  'Game Freak, dan The Pokémon Company. ':
      'Game Freak, and The Pokémon Company. ',
  'Gelap': 'Dark',
  'Generasi': 'Generation',
  'Halo, Pokémon Trainer!': 'Hello, Pokémon Trainer!',
  'Hantu': 'Ghost',
  'Hapus dari favorit': 'Remove from favorites',
  'Hapus dari Koleksi': 'Remove from Collection',
  'Hapus pencarian': 'Clear search',
  'Kecepatan': 'Speed',
  'Kemampuan': 'Abilities',
  'Kembali': 'Back',
  'Kembali ke Mondéx': 'Back to Mondéx',
  'Koleksi': 'Collection',
  'Koleksi masih kosong.\nKetuk dua kali kartu untuk menandai favorit atau tekan lama untuk menandai Pokémon yang dimiliki.': 'Your collection is empty.\nDouble tap a card to save a favorite or hold it to mark a Pokémon as owned.',
  'Koleksi di perangkat ini gagal dimuat.':
      'Could not load the collection on this device.',
  'Koleksi Saya': 'My Collection',
  'Kuis': 'Quiz',
  'Kuis Selesai!': 'Quiz Complete!',
  'Legendaris': 'Legendary',
  'Lihat Hasil': 'Show Results',
  'Lihat semua': 'View all',
  'Listrik': 'Electric',
  'Main Lagi': 'Play Again',
  'Memuat daftar Pokémon...': 'Loading Pokémon...',
  'Memuat data...': 'Loading...',
  'Memuat detail Pokémon...': 'Loading Pokémon details...',
  'Memuat koleksi...': 'Loading collection...',
  'Memuat rekomendasi...': 'Loading recommendations...',
  'Memutar...': 'Playing...',
  'Menyiapkan 10 soal kuis...': 'Preparing 10 questions...',
  'Mitos': 'Mythical',
  'MonDex adalah proyek kuliah tanpa tujuan komersial.':
      'MonDex is a noncommercial student project.',
  'Mulai Kuis': 'Start Quiz',
  'Naga': 'Dragon',
  'Nama A–Z': 'Name A–Z',
  'Nomor Menaik': 'Number ascending',
  'Nomor Menaik (#0001 – #1025)': 'Lowest number (#0001 – #1025)',
  'Nomor Menurun': 'Number descending',
  'Nomor Menurun (#1025 – #0001)': 'Highest number (#1025 – #0001)',
  'Peri': 'Fairy',
  'Periksa koneksi internet lalu coba lagi.':
      'Check your internet connection and try again.',
  'Pertahanan': 'Defense',
  'Pertahanan Khusus': 'Special Defense',
  'Petarung': 'Fighting',
  'Pokémon dan nama terkait adalah merek dagang Nintendo, ':
      'Pokémon and related names are trademarks of Nintendo, ',
  'Pokémon ini tidak memiliki evolusi.': 'This Pokémon does not evolve.',
  'Pokémon tidak ditemukan': 'Pokémon not found',
  'Progres koleksi': 'Collection progress',
  'Progres kuis saat ini akan hilang. Yakin mau meninggalkan kuis?':
      'You will lose your quiz progress. Do you want to leave?',
  'Psikis': 'Psychic',
  'Putar Suara': 'Play Cry',
  'Racun': 'Poison',
  'Rekomendasi': 'Recommended',
  'Reset Pencarian & Filter': 'Reset Search & Filters',
  'Rumput': 'Grass',
  'Salah': 'Incorrect',
  'Semua': 'All',
  'Semua Gen': 'All generations',
  'Serangan': 'Attack',
  'Serangan Khusus': 'Special Attack',
  'Serangga': 'Bug',
  'Server terlalu lama merespons. Coba lagi.':
      'The server took too long to respond. Try again.',
  'Siap menjelajahi dunia Pokémon?': 'Ready to explore the world of Pokémon?',
  'Siapa Pokémon Ini?': 'Who’s That Pokémon?',
  'Soal Berikutnya': 'Next Question',
  'Statistik Dasar': 'Base Stats',
  'Suara gagal diputar': 'Could not play sound',
  'Tambahkan ke favorit': 'Add to favorites',
  'Tambahkan ke Koleksi': 'Add to Collection',
  'Tanah': 'Ground',
  'Tebak 10 siluet Pokémon secara acak. Pilih satu nama yang benar dari 4 pilihan.': 'Guess 10 random Pokémon silhouettes. Pick the right name from four options.',
  'Tebak Siluet': 'Guess the Silhouette',
  'Tentang Pokémon': 'About Pokémon',
  'Terapkan Filter': 'Apply Filters',
  'Terbang': 'Flying',
  'Terjadi kesalahan saat memuat data Pokémon. Coba lagi.':
      'Unable to load Pokémon. Try again.',
  'Terjadi kesalahan saat memuat data.': 'Could not load data.',
  'Terjadi kesalahan.': 'Something went wrong.',
  'Terlalu banyak permintaan. Tunggu sebentar.':
      'Too many requests. Wait a moment and try again.',
  'Tidak ada koneksi internet. Periksa jaringanmu lalu coba lagi.':
      'No internet. Check your connection and try again.',
  'Tinggalkan Kuis?': 'Leave quiz?',
  'Tinggi': 'Height',
  'Total spesies belum tersedia.': 'Species count unavailable.',
  'Total spesies belum tersedia. Koleksi tersimpan di HP.':
      'Species count unavailable. Collection saved on this device.',
  'Tutup notifikasi': 'Dismiss notification',
  'Urutkan Berdasarkan': 'Sort by',
  'Ya, Tinggalkan': 'Leave quiz',
  'Siluet': 'Silhouette',
  'Tebak Nomor': 'Guess the Number',
  'Nomor': 'Number',
  'Mudah': 'Easy',
  'Sulit': 'Hard',
  'Riwayat skor': 'Score history',
  'Pengaturan kuis': 'Quiz settings',
  'Lima permainan terakhir di HP ini': 'Last five games on this device',
};
