import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'screens/login_screen.dart';
import 'screens/account_screen.dart';
// import 'screens/role_gate.dart';
// import 'screens/splash_screen.dart';
// import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ForestWatchApp());
}

class ForestWatchApp extends StatelessWidget {
  const ForestWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => FirestoreService()),
      ],
      child: MaterialApp(
        title: 'Forest Watch',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
          useMaterial3: true,

          // 👇 Global AppBar theme
          appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(255, 52, 146, 58), // Green
            foregroundColor: Colors.white, // Text/icons white
            elevation: 6, // Shadow
            centerTitle: true, // Title centered
            titleTextStyle: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
        ),
        home: const LoginScreen(), // Start app at login
        routes: {
          '/account': (_) => const AccountScreen(),
          // '/role': (_) => const RoleGate(),
          // '/splash': (_) => const SplashScreen(),
          // '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }
}
