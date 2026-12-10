
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  Future<void> _login() async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      await AuthService.signInWithGoogle();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('লগইন করা যায়নি: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AdorTheme.background,
              Color(0xFF30204D),
              AdorTheme.background,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 110,
                    width: 110,
                    decoration: BoxDecoration(
                      color: AdorTheme.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AdorTheme.secondary,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      color: AdorTheme.secondary,
                      size: 65,
                    ),
                  ),
                  const SizedBox(height: 28),

                  const Text(
                    'ADOR LIVE',
                    style: TextStyle(
                      color: AdorTheme.secondary,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'বন্ধুত্বের নতুন ঠিকানা',
                    style: TextStyle(
                      color: AdorTheme.textPrimary,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Join voice rooms and meet new friends.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AdorTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 45),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _login,
                      icon: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.login),
                      label: Text(
                        _loading
                            ? 'Please wait...'
                            : 'Continue with Google',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'By continuing, you agree to use Ador Live responsibly.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AdorTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

