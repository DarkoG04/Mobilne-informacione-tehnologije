import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Orders")),
        body: const Center(child: Text("Niste ulogovani.")),
      );
    }

    final q = FirebaseFirestore.instance
        .collection("orders")
        .where("userId", isEqualTo: uid)
        .orderBy("createdAt", descending: true);

    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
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
            return const Center(child: Text("Još uvek nema porudžbina."));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final data = docs[i].data();

              final totalPrice = (data["totalPrice"] ?? 0).toString();
              final totalQty = (data["totalQty"] ?? 0).toString();
              final status = (data["status"] ?? "unknown").toString();
              final method = (data["paymentMethod"] ?? "").toString();
              final createdAt = data["createdAt"];

              DateTime? dt;
              if (createdAt is Timestamp) dt = createdAt.toDate();

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openOrderDetails(context, data, docs[i].id),
                child: Container(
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
                        "Order #${docs[i].id.substring(0, 6).toUpperCase()}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text("Items: $totalQty   •   Total: $totalPrice"),
                      const SizedBox(height: 6),
                      Text("Status: $status   •   Pay: $method"),
                      if (dt != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          "${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}  "
                              "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}",
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openOrderDetails(
      BuildContext context,
      Map<String, dynamic> data,
      String orderId,
      ) {
    final items = (data["items"] as List?) ?? const [];
    final totalPrice = (data["totalPrice"] ?? 0).toString();
    final status = (data["status"] ?? "unknown").toString();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Order #${orderId.substring(0, 6).toUpperCase()}",
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 6),
              Text("Status: $status"),
              const SizedBox(height: 12),

              const Text(
                "Items",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),

              ...items.map((it) {
                final m = Map<String, dynamic>.from(it as Map);
                final title = (m["title"] ?? "").toString();
                final qty = (m["qty"] ?? 0).toString();
                final price = (m["price"] ?? 0).toString();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 12),
                      Text("x$qty"),
                      const SizedBox(width: 12),
                      Text(price),
                    ],
                  ),
                );
              }),

              const Divider(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Total: $totalPrice",
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
