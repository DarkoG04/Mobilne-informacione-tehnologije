import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../book/book_details.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Stream<List<String>> _favoriteIdsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      final data = doc.data();
      final favs = (data?['favoriteBooks'] as List<dynamic>?) ?? [];
      return favs.map((e) => e.toString()).where((id) => id.isNotEmpty).toList();
    });
  }

  Stream<List<Book>> _booksByIdsStream(List<String> ids) {
    if (ids.isEmpty) return Stream.value([]);

    // Firestore "whereIn" prima max 10 vrednosti u jednom upitu.
    // Za početak je dovoljno. Ako budeš imao više, podelićemo u batch.
    final chunk = ids.take(10).toList();

    return FirebaseFirestore.instance
        .collection('books')
        .where(FieldPath.documentId, whereIn: chunk)
        .snapshots()
        .map((snap) => snap.docs
        .map((d) => Book.fromMap(d.data() as Map<String, dynamic>, d.id))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favorites")),
      body: StreamBuilder<List<String>>(
        stream: _favoriteIdsStream(),
        builder: (context, favSnap) {
          if (favSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final ids = favSnap.data ?? [];
          if (ids.isEmpty) {
            return const Center(child: Text("No favorites yet"));
          }

          return StreamBuilder<List<Book>>(
            stream: _booksByIdsStream(ids),
            builder: (context, booksSnap) {
              if (booksSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final books = booksSnap.data ?? [];
              if (books.isEmpty) {
                return const Center(child: Text("Favorites are empty"));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: books.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final book = books[i];

                  return ListTile(
                    leading: _BookThumb(image: book.image),
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        BookDetailsScreen.routeName,
                        arguments: book.id,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _BookThumb extends StatelessWidget {
  final String? image;
  const _BookThumb({this.image});

  @override
  Widget build(BuildContext context) {
    final img = image;

    if (img == null || img.isEmpty) {
      return Container(
        width: 56,
        height: 56,
        color: Colors.grey.shade300,
      );
    }

    final provider = img.startsWith('http')
        ? NetworkImage(img)
        : AssetImage(img) as ImageProvider;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image(
        image: provider,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 56,
          height: 56,
          color: Colors.grey.shade300,
        ),
      ),
    );
  }
}
