import 'package:flutter/material.dart';
import 'package:forest_watch/widgets/mediaQuery.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final phoneC = TextEditingController();

  String selectedRole = 'User'; // default
  bool loading = false;

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    passC.dispose();
    phoneC.dispose();
    super.dispose();
  }

  Future<void> _signUp(AuthService auth) async {
    if (nameC.text.trim().isEmpty ||
        emailC.text.trim().isEmpty ||
        passC.text.trim().isEmpty ||
        phoneC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // 1️⃣ Sign up user
      await auth.signUpWithEmail(
        email: emailC.text.trim(),
        password: passC.text.trim(),
        name: nameC.text.trim(),
        phone: phoneC.text.trim(),
        role: selectedRole,
      );

      // 2️⃣ Refresh current user
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && !user.emailVerified) {
        // 3️⃣ Send verification email
        await user.sendEmailVerification();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Verification email sent. Please check your Gmail '
                '(including Spam folder) and verify before logging in.',
              ),
            ),
          );
        }

        // 4️⃣ Log out to prevent bypass
        await FirebaseAuth.instance.signOut();
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: Padding(
      padding: EdgeInsets.only(top: context.ht * 0.04,left: context.wt*.03,right: context.wt*.03),
        child: ListView(
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: emailC,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: passC,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneC,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone (+91...)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // 🔽 Role Dropdown
            DropdownButtonFormField<String>(
              value: selectedRole,
              decoration: const InputDecoration(
                labelText: 'Select Role',
                border: OutlineInputBorder(),
              ),
              items: ['User', 'Admin'].map((role) {
                return DropdownMenuItem(value: role, child: Text(role));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => selectedRole = value);
                }
              },
            ),
             SizedBox(height:context.ht*.04 ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                
                style: ElevatedButton.styleFrom(
                  backgroundColor:  Color.fromARGB(255, 52, 146, 58),
                  shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          )
                  ),
                onPressed: loading ? null : () => _signUp(auth),
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),

                      )
                    : const Text("Create Account",style: TextStyle(color: Colors.white,fontSize: 17),),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
