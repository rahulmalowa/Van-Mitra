import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:forest_watch/screens/admin_panel.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class RoleGate extends StatelessWidget {
  const RoleGate({super.key});

  Future<String?> _getUserRole(String uid) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      print("USER DATATATA >>>>>. ${snap.data()}");

      if (snap.exists) {
        final role = snap.data()?['role'];
        debugPrint("🔥 Role from Firestore: $role"); // 👈 Debug print
        return role?.toString().trim().toLowerCase(); // normalize
      }
      return null;
    } catch (e) {
      debugPrint("❌ Error fetching role: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const LoginScreen(); // if user not logged in
    }

    return FutureBuilder<String?>(
      future: _getUserRole(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text("Error fetching role")),
          );
        }

        final role = snapshot.data;
        debugPrint("✅ Final resolved role: $role");

        if (role == null) {
          return const Scaffold(
            body: Center(child: Text("Role not found in Firestore")),
          );
        }

        if (role == "admin") {
          return const AdminPanel();
        } else {
          return const HomeScreen();
        }
      },
    );
  }
}
