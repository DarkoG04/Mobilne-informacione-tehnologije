import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../orders/my_orders_screen.dart';
import 'edit_profile_screen.dart';
import '../loan/my_loans_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;
  String get _email => FirebaseAuth.instance.currentUser!.email ?? "";

  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection("users").doc(_uid);

  Future<void> _ensureUserDoc() async {
    final snap = await _userRef.get();
    if (snap.exists) return;

    await _userRef.set({
      "email": _email,
      "fullName": "",
      "phone": "",
      "country": "",
      "city": "",
      "address": "",
      "createdAt": FieldValue.serverTimestamp(),
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  void initState() {
    super.initState();
    _ensureUserDoc();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userRef.snapshots(),
      builder: (context, snap) {
        final data = snap.data?.data() ?? {};
        final fullName = (data["fullName"] ?? "").toString().trim();
        final phone = (data["phone"] ?? "").toString().trim();
        final country = (data["country"] ?? "").toString().trim();
        final city = (data["city"] ?? "").toString().trim();
        final address = (data["address"] ?? "").toString().trim();

        return Scaffold(
          appBar: AppBar(title: const Text("Profile")),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _headerCard(
                fullName: fullName.isEmpty ? "Your name" : fullName,
                email: _email,
              ),
              const SizedBox(height: 16),

              _sectionTitle("Account"),
              _tile(
                icon: Icons.edit,
                title: "Edit profile",
                subtitle: "Name, phone, address",
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(
                        initial: {
                          "fullName": fullName,
                          "phone": phone,
                          "country": country,
                          "city": city,
                          "address": address,
                        },
                      ),
                    ),
                  );
                },
              ),
              _tile(
                icon: Icons.lock_reset,
                title: "Change password",
                subtitle: "Send reset email",
                onTap: () async {
                  if (_email.isEmpty) return;
                  await FirebaseAuth.instance.sendPasswordResetEmail(email: _email);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Reset email sent.")),
                  );
                },
              ),
              _tile(
                icon: Icons.logout,
                title: "Logout",
                subtitle: "Sign out of your account",
                onTap: _logout,
                danger: true,
              ),

              const SizedBox(height: 18),

              _sectionTitle("Activity"),
              _tile(
                icon: Icons.receipt_long,
                title: "My Orders",
                subtitle: "View your orders",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
                  );
                },

              ),
              _tile(
                icon: Icons.bookmark_added,
                title: "My Loans",
                subtitle: "Borrowed books",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyLoansScreen()),
                  );
                },

              ),
              _tile(
                icon: Icons.favorite,
                title: "Favorites",
                subtitle: "Your saved books",
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Favorites screen not linked yet.")),
                  );
                },
              ),

              const SizedBox(height: 18),

              _sectionTitle("Address"),
              _infoCard(
                rows: [
                  _InfoRow("Phone", phone.isEmpty ? "-" : phone),
                  _InfoRow("Country", country.isEmpty ? "-" : country),
                  _InfoRow("City", city.isEmpty ? "-" : city),
                  _InfoRow("Address", address.isEmpty ? "-" : address),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _headerCard({required String fullName, required String email}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(email, style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        t,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListTile(
        leading: Icon(icon, color: danger ? Colors.red : null),
        title: Text(title, style: TextStyle(color: danger ? Colors.red : null)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _infoCard({required List<_InfoRow> rows}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: rows
            .map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  r.label,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
              Expanded(
                child: Text(
                  r.value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ))
            .toList(),
      ),
    );
  }
}

class _InfoRow {
  final String label;
  final String value;
  _InfoRow(this.label, this.value);
}
