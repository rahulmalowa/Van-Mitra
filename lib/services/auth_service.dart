// lib/services/auth_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ✅ GoogleSignIn instance with scopes — required for latest versions
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );

  /// Current Firebase user
  User? get currentUser => _auth.currentUser;

  /// Auth state changes stream
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  // ---------------- Email / Password ----------------
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _db.collection('users').doc(cred.user!.uid).set({
      'email': email,
      'name': name,
      'phone': phone,
      'profilePic': '',
      'role': role,
    }, SetOptions(merge: true));

    return cred;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  // ---------------- Google Sign-In ----------------
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);
      await _ensureUserDoc(userCred.user!);

      return userCred;
    } catch (e) {
      throw Exception('Google sign-in failed: $e');
    }
  }

  // ---------------- Facebook Sign-In ----------------
  Future<UserCredential?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success && result.accessToken != null) {
        final OAuthCredential credential = FacebookAuthProvider.credential(
          result.accessToken!.tokenString,
        );

        final userCred = await _auth.signInWithCredential(credential);
        await _ensureUserDoc(userCred.user!);

        return userCred;
      }
      return null;
    } catch (e) {
      throw Exception('Facebook sign-in failed: $e');
    }
  }

  // ---------------- Phone Auth (OTP) ----------------
  Future<String> sendOtp(
      String phoneNumber, {
        required void Function(PhoneAuthCredential) onAutoVerify,
        void Function(FirebaseAuthException)? onFailed,
        void Function(String verificationId)? onCodeSent,
      }) async {
    String verificationIdLocal = '';

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          await _auth.signInWithCredential(credential);
          onAutoVerify(credential);
        } catch (_) {}
      },
      verificationFailed: (FirebaseAuthException e) {
        if (onFailed != null) onFailed(e);
      },
      codeSent: (String verId, int? resendToken) {
        verificationIdLocal = verId;
        if (onCodeSent != null) onCodeSent(verId);
      },
      codeAutoRetrievalTimeout: (String verId) {
        verificationIdLocal = verId;
      },
      timeout: const Duration(seconds: 60),
    );

    return verificationIdLocal;
  }

  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final cred = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    final userCred = await _auth.signInWithCredential(cred);
    await _ensureUserDoc(userCred.user!);

    return userCred;
  }

  // ---------------- Sign Out ----------------
  Future<void> signOut() async {
    try {
      try {
        await _googleSignIn.disconnect();
      } catch (_) {}

      try {
        await FacebookAuth.instance.logOut();
      } catch (_) {}

      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign-out failed: $e');
    }
  }

  // ---------------- Private Helper ----------------
  Future<void> _ensureUserDoc(User user, {String role = 'user'}) async {
    final docRef = _db.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'email': user.email ?? '',
        'name': user.displayName ?? '',
        'phone': user.phoneNumber ?? '',
        'address': '',
        'profilePic': user.photoURL ?? '',
        'role': role, // ✅ role comes from parameter, default = "user"
      }, SetOptions(merge: true));
    } else {
      // Just in case you ever want to update role later, keep merge
      await docRef.set({
        'email': user.email ?? '',
        'name': user.displayName ?? '',
        'phone': user.phoneNumber ?? '',
        'profilePic': user.photoURL ?? '',
      }, SetOptions(merge: true));
    }
  }


  // get user role

//   Future<String?> getUserRole(String uid) async {
//   final doc = await FirebaseFirestore.instance
//       .collection('users')
//       .doc(uid)
//       .get();

//   if (doc.exists) {
//     return doc['role'] as String?;
//   }
//   return null;
// }


}

