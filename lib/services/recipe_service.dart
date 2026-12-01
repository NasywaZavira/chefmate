import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';
import '../data/recipe_data.dart';
import '../models/recipe.dart';

/// Membaca resep dari Firestore (koleksi 'recipes').
class RecipeService {
  final _db = FirebaseFirestore.instance;

  Future<List<Recipe>> fetchRecipes() async {
    final snapshot = await _db.collection('recipes').get();
    return snapshot.docs.map((doc) {
      final d = doc.data();
      return Recipe(
        id: doc.id,
        title: d['title'] as String? ?? '',
        time: d['time'] as String? ?? '',
        difficulty: d['difficulty'] as String? ?? '',
        servings: (d['servings'] as num?)?.toInt() ?? 1,
        categoryId: d['categoryId'] as String? ?? '',
        ingredients: ((d['ingredients'] as List?) ?? [])
            .map((e) => Ingredient(
          name: e['name'] as String? ?? '',
          amount: e['amount'] as String? ?? '',
          available: e['available'] as bool? ?? true,
        ))
            .toList(),
        equipment: List<String>.from(d['equipment'] as List? ?? []),
        steps: List<String>.from(d['steps'] as List? ?? []),
      );
    }).toList();
  }

  Future<void> loadCategories() async {
    final snapshot = await _db.collection('categories').get();
    final list = snapshot.docs
        .map((d) => Category(
      id: d.id,
      name: d.data()['name'] as String? ?? '',
    ))
        .toList();
    if (list.isEmpty) return;
    categories
      ..clear()
      ..addAll(list);
  }

  /// Ambil dari Firestore, lalu ganti isi dummyRecipes supaya semua layar
  /// yang sudah memakai dummyRecipes otomatis ikut data Firebase.
  /// Kalau gagal atau kosong, data lokal dibiarkan (aman sebagai cadangan).
  Future<void> loadIntoApp() async {
    await loadCategories();
    final recipes = await fetchRecipes();
    if (recipes.isEmpty) return;
    dummyRecipes
      ..clear()
      ..addAll(recipes);
  }
}