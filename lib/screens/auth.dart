import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';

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
  bool busy = false, hide = true;

  @override
  void dispose() {
    for (final c in [name, email, pass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final error = await store.signIn(email.text.trim().toLowerCase(), pass.text, name: register ? name.text.trim() : null);
    if (!mounted) return;
    setState(() => busy = false);
    if (error != null) return toast(context, error, icon: Icons.error_outline);
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Shell()), (_) => false);
  }

  void demo(String mail) {
    email.text = mail;
    pass.text = '123456';
    setState(() => register = false);
    submit();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: paper,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                  style: IconButton.styleFrom(backgroundColor: card), onPressed: () => Navigator.maybePop(context), icon: Icon(Icons.arrow_back_rounded, color: ink)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(fit: StackFit.expand, children: [
                Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [sage, paper]))),
                Padding(
                  padding: const EdgeInsets.only(top: 50),
                  child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: art(register ? 'register' : 'login', 230).withKey(register)),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Form(
              key: form,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Column(key: ValueKey(register), crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(register ? 'Create your account' : 'Welcome back 👋', style: heading(30)),
                      const SizedBox(height: 6),
                      Text(register ? 'Use your university email to join the campus community.' : 'Log in to see what\'s been lost and found today.',
                          style: type(15.5, 400, muted)),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: register ? field(name, 'Full name', icon: Icons.person_outline_rounded) : const SizedBox(width: double.infinity),
                  ),
                  field(email, 'University email', icon: Icons.alternate_email_rounded, hint: 'you@cust.pk', keyboard: TextInputType.emailAddress,
                      check: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid email'),
                  field(pass, 'Password', icon: Icons.lock_outline_rounded, secret: hide,
                      check: (v) => (v ?? '').length >= 6 ? null : 'Use at least 6 characters',
                      suffix: IconButton(onPressed: () => setState(() => hide = !hide), icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: muted))),
                  if (!register)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          if (!email.text.contains('@')) return toast(context, 'Enter your email first', icon: Icons.info_outline);
                          final message = await store.resetPassword(email.text.trim());
                          if (context.mounted) toast(context, message, icon: Icons.mail_outline);
                        },
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: busy
                        ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: onPine))
                        : Text(register ? 'Create account' : 'Log in'),
                  ),
                  const SizedBox(height: 14),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(register ? 'Already have an account?' : 'New to Findly?', style: type(15, 400, muted)),
                    TextButton(onPressed: () => setState(() => register = !register), child: Text(register ? 'Log in' : 'Sign up')),
                  ]),
                  if (!store.cloud) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: Divider(color: line)),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('Try the demo', style: type(13, 600, muted))),
                      Expanded(child: Divider(color: line)),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: OutlinedButton.icon(onPressed: busy ? null : () => demo('demo@cust.pk'), icon: const Icon(Icons.school_outlined, size: 20), label: const Text('Student'))),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton.icon(onPressed: busy ? null : () => demo('admin@cust.pk'), icon: const Icon(Icons.shield_outlined, size: 20), label: const Text('Admin'))),
                    ]),
                  ],
                ]),
              ),
            ),
          ),
        ]),
      );
}

extension on Widget {
  Widget withKey(Object k) => KeyedSubtree(key: ValueKey(k), child: this);
}
