import 'package:flutter/material.dart';

import '../app_language.dart';
import '../providers/collection_provider.dart';

/// true jika ditambah, false jika dihapus, null jika gagal disimpan.
Future<bool?> saveCollectionChange(
  BuildContext context,
  Future<bool> change,
) async {
  try {
    return await change;
  } on CollectionSaveException catch (error) {
    if (!context.mounted) return null;
    final message = error.notReady
        ? context.tr(
            'Koleksi belum siap. Buka tab Koleksi untuk memuat ulang.',
            'Collection is not ready. Open the Collection tab to reload it.',
          )
        : context.tr(
            'Koleksi gagal disimpan. Coba lagi.',
            'Could not save your collection. Try again.',
          );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    return null;
  }
}
