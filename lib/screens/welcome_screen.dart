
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
  bool sinhala = true;
  AuthMode mode = AuthMode.login;
  bool loading = false;
  bool obscurePassword = true;
  String educationType = 'school';

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final institutionController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String tr(String si, String en) => sinhala ? si : en;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    institutionController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> submitAuth() async {
    if (loading) return;

    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final auth = Supabase.instance.client.auth;

      if (mode == AuthMode.login) {
        await auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
        );
      } else {
        final response = await auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
          data: {
            'display_name': nameController.text.trim(),
            'education_type': educationType,
            'institution_name': institutionController.text.trim(),
            'account_type': 'student',
          },
        );

        if (!mounted) return;

        showMessage(
          response.session == null
              ? tr(
                  'ගිණුම සෑදුවා. Email එක තහවුරු කරන්න.',
                  'Account created. Please confirm your email.',
                )
              : tr(
                  'ගිණුම සාර්ථකව සෑදුවා.',
                  'Account created successfully.',
                ),
        );
      }
    } on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      showMessage(
        tr(
          'දෝෂයක් ඇති වුණා. නැවත උත්සාහ කරන්න.',
          'Something went wrong. Please try again.',
        ),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLogin = mode == AuthMode.login;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 18,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() => sinhala = !sinhala);
                      },
                      icon: const Icon(Icons.language_rounded),
                      label: Text(
                        sinhala ? 'සිංහල | English' : 'English | සිංහල',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  Center(
                    child: Container(
                      height: 108,
                      width: 108,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF7652D6),
                            Color(0xFFAD86F5),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(31),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7652D6)
                                .withValues(alpha: .22),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 54,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'DayMate',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF302348),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    tr(
                      'ඔබේ අධ්‍යාපන කටයුතු පහසු කරගන්න.',
                      'Make your education life easier.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF766D86),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE7FA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        _modeButton(
                          'Login',
                          isLogin,
                          () => setState(
                            () => mode = AuthMode.login,
                          ),
                        ),
                        _modeButton(
                          tr('ගිණුමක් සාදන්න', 'Create Account'),
                          !isLogin,
                          () => setState(
                            () => mode = AuthMode.signUp,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    isLogin
                        ? tr(
                            'නැවත සාදරයෙන් පිළිගනිමු!',
                            'Welcome back!',
                          )
                        : tr(
                            'DayMate සමඟ එක්වන්න',
                            'Join DayMate',
                          ),
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF302348),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    isLogin
                        ? tr(
                            'ඔබගේ ගිණුමට ඇතුළු වන්න.',
                            'Sign in to your account.',
                          )
                        : tr(
                            'ශිෂ්‍ය ගිණුමක් සාදාගන්න.',
                            'Create your student account.',
                          ),
                    style: const TextStyle(
                      color: Color(0xFF766D86),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Form(
                    key: formKey,
                    child: Column(
                      children: [
                        if (!isLogin) ...[
                          _field(
                            nameController,
                            tr('සම්පූර්ණ නම', 'Full name'),
                            Icons.person_outline,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? tr(
                                        'නම ඇතුළත් කරන්න',
                                        'Enter your name',
                                      )
                                    : null,
                          ),

                          const SizedBox(height: 13),

                          DropdownButtonFormField<String>(
                            value: educationType,
                            decoration: InputDecoration(
                              labelText: tr(
                                'ඔබ අධ්‍යාපනය ලබන්නේ කොහේද?',
                                'Where do you study?',
                              ),
                              prefixIcon: const Icon(
                                Icons.school_outlined,
                              ),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'university',
                                child: Text(
                                  tr('විශ්වවිද්‍යාලය', 'University'),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'school',
                                child: Text(
                                  tr('පාසල', 'School'),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'daham_pasala',
                                child: Text(
                                  tr('දහම් පාසල', 'Daham Pasala'),
                                ),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() {
                                educationType = v ?? 'school';
                              });
                            },
                          ),

                          const SizedBox(height: 13),

                          _field(
                            institutionController,
                            tr(
                              'ආයතනයේ නම (විකල්පයි)',
                              'Institution name (optional)',
                            ),
                            Icons.apartment_outlined,
                          ),

                          const SizedBox(height: 13),
                        ],

                        _field(
                          emailController,
                          tr('Email ලිපිනය', 'Email address'),
                          Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) =>
                              (v == null ||
                                  !v.contains('@') ||
                                  !v.contains('.'))
                                  ? tr(
                                      'නිවැරදි Email ලිපිනයක් ඇතුළත් කරන්න',
                                      'Enter a valid email address',
                                    )
                                  : null,
                        ),

                        const SizedBox(height: 13),

                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          validator: (v) =>
                              (v == null || v.length < 6)
                                  ? tr(
                                      'අවම අක්ෂර 6ක් ඇතුළත් කරන්න',
                                      'Use at least 6 characters',
                                    )
                                  : null,
                          decoration: InputDecoration(
                            labelText: tr('මුරපදය', 'Password'),
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: loading ? null : submitAuth,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF7652D6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isLogin
                                  ? tr('Login කරන්න', 'Log In')
                                  : tr('ගිණුම සාදන්න', 'Create Account'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    tr(
                      'විශ්වවිද්‍යාල • පාසල් • දහම් පාසල් සිසුන් සඳහා',
                      'For university • school • Daham Pasala students',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF948BA2),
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

  Widget _modeButton(
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 8,
          ),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: selected
                  ? const Color(0xFF7652D6)
                  : const Color(0xFF766D86),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
