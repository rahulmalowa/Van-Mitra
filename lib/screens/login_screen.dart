// Login screen: Email/Password + Google + Facebook + Phone (navigate to phone screen)

// Login screen: Email/Password + Google + Facebook + Phone (navigate to phone screen)

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:forest_watch/screens/admin_panel.dart';
import 'package:forest_watch/screens/home_screen.dart';
import 'package:forest_watch/screens/role_gate.dart';
import 'package:forest_watch/widgets/mediaQuery.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../widgets/ui.dart';
import 'signup_screen.dart';
import 'phone_auth_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }
  //=========================================================================

  Future<void> _handleLogin(AuthService auth) async {
    if (emailC.text.trim().isEmpty || passC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter email & password")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // ✅ Sign in with email & password
      final userCred = await auth.signInWithEmail(
        email: emailC.text.trim(),
        password: passC.text.trim(),
      );

      if (userCred.user != null) {
        if (!mounted) return;

        // RoleGate pe redirect karo
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RoleGate()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Login failed')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    //final mq = MediaQuery.of(context);
    final auth = context.read<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Login',)),
      body: SingleChildScrollView(
        // ✅ overflow avoid karega
        padding: EdgeInsets.only(top: context.ht * 0.04,left: context.wt*.03,right: context.wt*.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FWTextField(
              controller: emailC,
              hint: 'Email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            FWTextField(
              controller: passC,
              hint: 'Password',
              obscure: true,
              keyboardType: TextInputType.visiblePassword,
            ),
             SizedBox(height: context.ht*.02),

            FWButton(
              text: 'Login',
            //  textStyle: TextStyle(
            //   fontSize: 18
            //  ),
              loading: loading,
              onPressed: () => _handleLogin(auth),
            ),

            SizedBox(height: context.wt*.0005),

            FWButton(
              text: 'Continue with Google',
              onPressed: () async {
                try {
                  await auth.signInWithGoogle();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              
            ),

             SizedBox(height: context.wt*.0005),

            FWButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PhoneAuthScreen()),
              ),
              text: 'Login with Phone',
            ),

            SizedBox(height: context.wt*.0005),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don’t have an account? "),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: const Color.fromARGB(255, 24, 88, 17) ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  ),
                   child: const Padding(
    padding: EdgeInsets.only(right: 5), // 👈 padding
    child: Text(
      'Sign up',
      style: TextStyle(fontSize: 14),
    ),
  ),
                ),
              ],
            ),
         
           InkWell(
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
  ),
 // 👈 padding dena zaroori hai ripple effect dikhane ke liye
 
   child: Padding(
    padding: EdgeInsets.only(left: context.wt*.3), // 👈 padding all sides
    child: Text(
      'Forgot Password?',
      style: TextStyle(
        fontSize: 14,
        color: const Color.fromARGB(255, 24, 88, 17),
        //decoration: TextDecoration.underline, // optional
      ),
    ),
  ),
           )


          ],
        ),
      ),
    );
  }
}
