// AppUser model: Firestore "users" document ko Dart object me map karta hai
// Har field ke sath comment diya gaya hai.

import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;            // Firebase Auth user id
  final String? email;         // user email (null ho sakti hai, phone-only users ke liye)
  final String name;           // display name
  final String phone;          // phone number
  final String address;        // address text
  final String profilePic;     // Firebase Storage URL of profile image
  final String role;           // "user" ya "officer" (admin panel access ke liye)

  AppUser({
    required this.uid,
    this.email,
    required this.name,
    required this.phone,
    required this.address,
    required this.profilePic,
    required this.role,
  });

  // Firestore se construct karna
  
  factory AppUser.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AppUser(
      uid: doc.id,
      email: data['email'],
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      profilePic: data['profilePic'] ?? '',
      role: data['role'] ?? 'user',
    );
  }

  // Firestore me save karne ke liye map
  Map<String, dynamic> toMap() => {
    'email': email,
    'name': name,
    'phone': phone,
    'address': address,
    'profilePic': profilePic,
    'role': role,
  };
}
