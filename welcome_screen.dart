import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';

enum AuthMode { login, signUp }

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const purple = Color(0xFF7652D6);
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  AuthMode mode = AuthMode.login;
  bool loading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an email and a password with at least 6 characters.')),
      );
      return;
    }
    if (!AppConfigCheck.configured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supabase is not configured yet. Add your project URL and anon key in app_config.dart.')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      if (mode == AuthMode.login) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } else {
        await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Container(
                    height: 92,
                    width: 92,
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 52),
                  ),
                  const SizedBox(height: 24),
                  const Text('DayMate', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: purple)),
                  const SizedBox(height: 8),
                  const Text('Make every study day count.', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.black54)),
                  const SizedBox(height: 36),
                  SegmentedButton<AuthMode>(
                    segments: const [
                      ButtonSegment(value: AuthMode.login, label: Text('Login')),
                      ButtonSegment(value: AuthMode.signUp, label: Text('Sign Up')),
                    ],
                    selected: {mode},
                    onSelectionChanged: (value) => setState(() => mode = value.first),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                        icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: loading ? null : submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: purple,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: loading
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(mode == AuthMode.login ? 'Login' : 'Create account'),
                  ),
                  const SizedBox(height: 14),
                  const Text('For students • Sinhala & English support planned',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.black45)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppConfigCheck {
  static bool get configured {
    try {
      return Supabase.instance.client.auth.currentSession != null ||
          Supabase.instance.client.rest.url.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
