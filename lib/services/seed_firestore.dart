import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/recipe_data.dart';

/// Upload satu kali: kategori + 20 resep dari recipe_data.dart ke Firestore.
/// Rules mewajibkan login, jadi panggil fungsi ini HANYA saat user sudah login.
/// Setelah sukses sekali, hapus pemanggilnya (biar tidak ter-upload berulang).
Future<void> seedFirestore() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  for (final c in categories) {
    batch.set(db.collection('categories').doc(c.id), {
      'name': c.name,
    });
  }

  for (final r in dummyRecipes) {
    batch.set(db.collection('recipes').doc(r.id), {
      'title': r.title,
      'time': r.time,
      'difficulty': r.difficulty,
      'servings': r.servings,
      'categoryId': r.categoryId,
      'ingredients': r.ingredients
          .map((i) => {
                'name': i.name,
                'amount': i.amount,
                'available': i.available,
              })
          .toList(),
      'equipment': r.equipment,
      'steps': r.steps,
    });
  }

  await batch.commit();
}
