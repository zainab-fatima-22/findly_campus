import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 24),
            art('welcome', 300),
            const SizedBox(height: 32),
            Text('Lost it on campus? Find it here.', style: heading(32)),
            const SizedBox(height: 10),
            Text('Report lost things, post what you find and return them to their owners.', style: type(17)),
            const SizedBox(height: 28),
            FilledButton(onPressed: () => open(context, const AuthScreen(register: true)), child: const Text('Get started')),
            TextButton(onPressed: () => open(context, const AuthScreen()), child: Text('I already have an account', style: type(16, 600, pine))),
          ]),
        ),
      );
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.register = false});
  final bool register;
  @override
  State<AuthScreen> createState() => _AuthState();
}

class _AuthState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), email = TextEditingController(), pass = TextEditingController();
  late bool register = widget.register;

  @override
  void dispose() {
    for (final c in [name, email, pass]) {
      c.dispose();
    }
    super.dispose();
  }

  bool busy = false;

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final error = await store.signIn(email.text.trim().toLowerCase(), pass.text, name: register ? name.text.trim() : null);
    if (!mounted) return;
    setState(() => busy = false);
    if (error != null) return toast(context, error);
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Shell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            art(register ? 'register' : 'login'),
            const SizedBox(height: 20),
            Text(register ? 'Create your account' : 'Welcome back', style: heading(28)),
            const SizedBox(height: 18),
            if (register) field(name, 'Full name'),
            field(email, 'Email', check: (v) => (v ?? '').contains('@') ? null : 'Enter a valid email'),
            field(pass, 'Password', secret: true, check: (v) => (v ?? '').length >= 6 ? null : 'Use at least 6 characters'),
            FilledButton(onPressed: busy ? null : submit, child: Text(register ? 'Create account' : 'Log in')),
            if (!register)
              TextButton(
                onPressed: () async {
                  if (!email.text.contains('@')) return toast(context, 'Enter your email first');
                  final message = await store.resetPassword(email.text.trim());
                  if (context.mounted) toast(context, message);
                },
                child: Text('Forgot password?', style: type(16, 500, pine)),
              ),
            TextButton(onPressed: () => setState(() => register = !register), child: Text(register ? 'Log in instead' : 'Create a new account', style: type(16, 600, pine))),
          ]),
        ),
      );
}
