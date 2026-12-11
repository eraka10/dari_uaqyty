import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

// Тіркелу экраны (Firebase Authentication)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final auth = AuthService();

  bool isLoading = false;
  bool hidePassword = true;

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);
    final email = emailController.text.trim();
    try {
      await auth.register(email, passwordController.text);
      try {
        await StorageService().saveLastEmail(email);
      } catch (_) {}
      if (!mounted) return;
      // Тіркелген соң AuthGate басты экранды көрсетеді — осы экранды жабамыз
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  title: 'Тіркелу',
                  subtitle: 'Деректеріңіз бұлтта сақталады\nжәне кез келген құрылғыдан қолжетімді',
                ),
                const SizedBox(height: 28),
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
                const SizedBox(height: 18),
                const FieldLabel('Құпиясөзді қайталаңыз'),
                TextFormField(
                  controller: confirmController,
                  obscureText: hidePassword,
                  decoration: const InputDecoration(
                    hintText: 'Құпиясөзді қайта енгізіңіз',
                    prefixIcon: Icon(Icons.lock_reset_rounded),
                  ),
                  validator: (value) {
                    if (value != passwordController.text) return 'Құпиясөздер сәйкес емес';
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: isLoading ? null : register,
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Тіркелу'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
