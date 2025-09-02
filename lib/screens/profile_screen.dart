// Profile: name/phone/address + profile photo change + save to Firestore + Logout confirmation

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../widgets/ui.dart';
import 'login_screen.dart'; // <-- import your login screen

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameC = TextEditingController();
  final phoneC = TextEditingController();
  final addrC = TextEditingController();

  String profileUrl = '';
  File? localImage;
  bool saving = false;

  @override
  void dispose() {
    nameC.dispose();
    phoneC.dispose();
    addrC.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _loadUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {};
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    return doc.data() ?? {};
  }

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (x != null && mounted) {
      setState(() => localImage = File(x.path));
    }
  }

  Future<void> _saveProfile(FirestoreService fs, String uid) async {
    if (saving) return;
    setState(() => saving = true);

    try {
      String url = profileUrl;

      if (localImage != null) {
        url = await StorageService().uploadProfileImage(
          file: localImage!,
          uid: uid,
        );
      }

      await fs.updateUser(uid, {
        'name': nameC.text.trim(),
        'phone': phoneC.text.trim(),
        'address': addrC.text.trim(),
        'profilePic': url,
      });

      if (!mounted) return;
      setState(() {
        profileUrl = url;
        localImage = null;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Save failed: $e")));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: true, // tap outside to dismiss
      builder: (context) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // Cancel
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), // OK
            child: const Text("OK"),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final fs = context.read<FirestoreService>();

    if (uid == null) {
      return const Scaffold(body: Center(child: Text("No user logged in")));
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: _loadUserData(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final d = snapshot.data!;
        nameC.text = d['name'] ?? '';
        phoneC.text = d['phone'] ?? '';
        addrC.text = d['address'] ?? '';
        profileUrl = d['profilePic'] ?? '';

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Profile'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: _confirmLogout,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundImage: localImage != null
                            ? FileImage(localImage!)
                            : (profileUrl.isNotEmpty
                                      ? NetworkImage(profileUrl)
                                      : null)
                                  as ImageProvider<Object>?,
                        child: (localImage == null && profileUrl.isEmpty)
                            ? const Icon(Icons.person, size: 48)
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: InkWell(
                          onTap: _pickImage,
                          child: const CircleAvatar(
                            radius: 16,
                            child: Icon(Icons.edit, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FWTextField(
                  controller: nameC,
                  hint: 'Name',
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 8),
                FWTextField(
                  controller: phoneC,
                  hint: 'Phone',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 8),
                FWTextField(
                  controller: addrC,
                  hint: 'Address',
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 12),
                FWButton(
                  text: 'Save',
                  loading: saving,
                  onPressed: () => _saveProfile(fs, uid), 
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
