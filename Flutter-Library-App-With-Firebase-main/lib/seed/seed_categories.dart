import 'package:cloud_firestore/cloud_firestore.dart';

Future<Map<String, String>> seedCategories() async {
  final categoriesRef = FirebaseFirestore.instance.collection('categories');

  final existing = await categoriesRef.get();
  for (final d in existing.docs) {
    await d.reference.delete();
  }

  // (Opcionalno) obriši postojeće kategorije:
  // final existing = await categoriesRef.get();
  // for (final d in existing.docs) { await d.reference.delete(); }

  final names = <String>[
    'Fiction',
    'Mystery',
    'Fantasy',
    'Romance',
    'Thriller',
    'Biography',
    'History',
  ];

  final batch = FirebaseFirestore.instance.batch();
  final Map<String, String> idsByName = {};

  for (final name in names) {
    final doc = categoriesRef.doc(); // generiše ID
    idsByName[name.toLowerCase()] = doc.id; // npr "fiction" -> docId
    batch.set(doc, {
      'name': name,
      'description': '$name books',
    });
  }

  await batch.commit();
  return idsByName;
}
