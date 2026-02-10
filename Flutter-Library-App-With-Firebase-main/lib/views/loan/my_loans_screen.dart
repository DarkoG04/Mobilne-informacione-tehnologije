import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyLoansScreen extends StatelessWidget {
  const MyLoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Loans")),
        body: const Center(child: Text("Niste ulogovani.")),
      );
    }

    final q = FirebaseFirestore.instance
        .collection("loans")
        .where("userId", isEqualTo: uid)
        .orderBy("borrowedAt", descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text("My Loans")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: q.snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text("Greška: ${snap.error}"));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Još uvek nema pozajmica."));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final data = docs[i].data();

              final bookId = (data["bookId"] ?? "").toString();
              final borrowedAt = data["borrowedAt"];
              final returnDate = data["returnDate"];

              DateTime? borrowed;
              if (borrowedAt is Timestamp) borrowed = borrowedAt.toDate();

              // returnDate ti je trenutno null ili string, pa pazimo:
              String returnedText = "Not returned";
              if (returnDate != null) returnedText = returnDate.toString();

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Book ID: $bookId",
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (borrowed != null)
                      Text(
                        "Borrowed: ${borrowed.day.toString().padLeft(2, '0')}.${borrowed.month.toString().padLeft(2, '0')}.${borrowed.year}",
                      ),
                    const SizedBox(height: 6),
                    Text("Return: $returnedText"),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
