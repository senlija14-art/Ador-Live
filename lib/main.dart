
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart' as firebase_core;

import 'app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? startupError;

  try {
    await firebase_core.Firebase.initializeApp();
  } catch (e, stack) {
    startupError = e.toString();
    debugPrint('FIREBASE STARTUP ERROR: $e');
    debugPrintStack(stackTrace: stack);
  }

  runApp(AdorLiveApp(startupError: startupError));
}

class AdorLiveApp extends StatelessWidget {
  final String? startupError;

  const AdorLiveApp({
    super.key,
    this.startupError,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ador Live',
      debugShowCheckedModeBanner: false,
      theme: AdorTheme.lightTheme,
      home: startupError != null
          ? Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 65,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Ador Live চালু হতে সমস্যা হয়েছে',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 15),
                      SelectableText(
                        startupError!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : StreamBuilder(
              stream: FirebaseService.authStateChanges,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Scaffold(
                    body: Center(
                      child: Text(
                        'Firebase সংযোগে সমস্যা হয়েছে।',
                      ),
                    ),
                  );
                }

                if (snapshot.data != null) {
                  return const HomeScreen();
                }

                return const LoginScreen();
              },
            ),
    );
  }
}
