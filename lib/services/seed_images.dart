import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/recipe_data.dart';
import '../utils/recipe_image_path.dart';

/// Sekali jalan: menambah field imageAsset (path foto lokal) ke tiap resep
/// di Firestore. Memakai merge, jadi field lain tidak berubah.
/// Hapus pemanggilnya setelah sukses sekali.
Future<void> seedImageAssets() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  for (final r in dummyRecipes) {
    batch.set(
      db.collection('recipes').doc(r.id),
      {'imageAsset': recipeImagePath(r.title)},
      SetOptions(merge: true),
    );
  }

  await batch.commit();
}