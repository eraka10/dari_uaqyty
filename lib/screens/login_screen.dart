import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import 'register_screen.dart';

// Жүйеге кіру экраны (Firebase Authentication)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = AuthService();
  final storage = StorageService();

  bool isLoading = false;
  bool hidePassword = true;

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  // Соңғы кірген email-ді жергілікті жадтан алу
  Future<void> _loadLastEmail() async {
    try {
      final email = await storage.loadLastEmail();
      if (mounted && email.isNotEmpty) emailController.text = email;
    } catch (_) {}
  }

  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);
    final email = emailController.text.trim();
    try {
      await auth.login(email, passwordController.text);
      try {
        await storage.saveLastEmail(email);
      } catch (_) {}
      // Сәтті кірген соң AuthGate өзі басты экранды ашады
    } catch (error) {
      showMessage(authErrorMessage(error));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> resetPassword() async {
    final email = emailController.text.trim();
    if (!isValidEmail(email)) {
      showMessage('Алдымен дұрыс email енгізіңіз');
      return;
    }
    try {
      await auth.resetPassword(email);
      showMessage('Құпиясөзді қалпына келтіру сілтемесі $email поштасына жіберілді');
    } catch (error) {
      showMessage(authErrorMessage(error));
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    title: 'Қош келдіңіз!',
                    subtitle: 'Дәрі кестесі мен кездесулерге кіру үшін\nаккаунтыңызға кіріңіз',
                  ),
                  const SizedBox(height: 32),
                  const FieldLabel('Email'),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      hintText: 'example@mail.com',
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Email енгізіңіз';
                      if (!isValidEmail(text)) return 'Email форматы қате';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  const FieldLabel('Құпиясөз'),
                  TextFormField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: InputDecoration(
                      hintText: 'Кемінде 6 таңба',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => hidePassword = !hidePassword),
                      ),
                    ),
                    validator: (value) {
                      if ((value ?? '').isEmpty) return 'Құпиясөзді енгізіңіз';
                      if (value!.length < 6) return 'Кемінде 6 таңба';
                      return null;
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: isLoading ? null : resetPassword,
                      child: const Text('Құпиясөзді ұмыттыңыз ба?'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: isLoading ? null : login,
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Text('Кіру'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Аккаунтыңыз жоқ па?',
                          style: TextStyle(color: AppColors.textMuted)),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                ),
                        child: const Text('Тіркелу'),
                      ),
                    ],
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

// Кіру/тіркелу экрандарының ортақ тақырыбы
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(color: Color(0x400F766E), blurRadius: 24, offset: Offset(0, 10)),
            ],
          ),
          child: const Icon(Icons.medication_rounded, size: 46, color: Colors.white),
        ),
        const SizedBox(height: 16),
        const Text(
          'Dari Uaqyty',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.text),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.4),
        ),
      ],
    );
  }
}
