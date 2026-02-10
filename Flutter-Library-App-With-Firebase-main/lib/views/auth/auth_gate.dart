import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:library_app/views/init_screen.dart';
import 'package:library_app/views/guest/guest_init_screen.dart';

class AuthGate extends StatelessWidget {
  static const routeName = "/auth-gate";
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snap.data;
        if (user == null) {
          return const GuestInitScreen();
        }
        return const InitScreen();
      },
    );
  }
}
