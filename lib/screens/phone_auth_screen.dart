// Phone auth: pehle phone number lo → sendOtp → OTP enter → verify

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:forest_watch/widgets/mediaQuery.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../widgets/ui.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final phoneC = TextEditingController();
  final otpC = TextEditingController();
  String? verificationId;
  bool sending = false;
  bool verifying = false;

  @override
  void dispose() {
    phoneC.dispose();
    otpC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Phone Login',)),
      body: Padding(
           padding: EdgeInsets.only(top: context.ht * 0.35,left: context.wt*.03,right: context.wt*.03),
        child: Column(
          children: [
            FWTextField(
              controller: phoneC,
              hint: 'Phone (+91XXXXXXXXXX)',
              keyboardType: TextInputType.phone, // ✅ fixed
            ),
            const SizedBox(height: 8),
            FWButton(
              text: 'Send OTP',
              loading: sending,
              onPressed: () async {
                if (phoneC.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter phone number")),
                  );
                  return;
                }

                setState(() => sending = true);
                try {
                  final vId = await auth.sendOtp(
                    phoneC.text.trim(),
                    onAutoVerify: (cred) async {
                      // Auto verification scenario: directly sign-in
                      await FirebaseAuth.instance.signInWithCredential(cred);
                    },
                  );
                  if (mounted) {
                    setState(() => verificationId = vId);
                  }
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                } finally {
                  if (mounted) setState(() => sending = false);
                }
              }, 
            ),
            if (verificationId != null) ...[
              const SizedBox(height: 16),
              FWTextField(
                controller: otpC,
                hint: 'Enter OTP',
                keyboardType: TextInputType.number, // ✅ fixed
              ),
              const SizedBox(height: 8),
              FWButton(
                text: 'Verify OTP',
                loading: verifying,
                onPressed: () async {
                  if (otpC.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please enter OTP")),
                    );
                    return;
                  }

                  setState(() => verifying = true);
                  try {
                    await auth.verifyOtp(
                      verificationId: verificationId!,
                      smsCode: otpC.text.trim(),
                    );
                    if (mounted) Navigator.pop(context);
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  } finally {
                    if (mounted) setState(() => verifying = false);
                  }
                }, 
              ),
            ]
          ],
        ),
      ),
    );
  }
}
