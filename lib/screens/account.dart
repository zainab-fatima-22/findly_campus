import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {
  final nameForm = GlobalKey<FormState>(), passForm = GlobalKey<FormState>();
  final name = TextEditingController(text: store.userName), old = TextEditingController(), fresh = TextEditingController();

  @override
  void dispose() {
    for (final c in [name, old, fresh]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save(GlobalKey<FormState> form, Future<String?> Function() action, String done) async {
    if (!form.currentState!.validate()) return;
    final error = await action();
    if (mounted) toast(context, error ?? done);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Account settings')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Form(
            key: nameForm,
            child: Column(children: [
              field(name, 'Full name'),
              FilledButton(onPressed: () => save(nameForm, () => store.rename(name.text.trim()), 'Name saved'), child: const Text('Save name')),
            ]),
          ),
          const SizedBox(height: 28),
          Text('Change password', style: heading(22)),
          const SizedBox(height: 12),
          Form(
            key: passForm,
            child: Column(children: [
              field(old, 'Current password', secret: true),
              field(fresh, 'New password', secret: true, check: (v) => (v ?? '').length >= 6 ? null : 'Use at least 6 characters'),
              FilledButton(onPressed: () => save(passForm, () => store.changePassword(old.text, fresh.text), 'Password changed'), child: const Text('Change password')),
            ]),
          ),
        ]),
      );
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminState();
}

class _AdminState extends State<AdminScreen> {
  String filter = 'all';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Admin panel')),
        body: ListenableBuilder(
          listenable: store,
          builder: (_, __) {
            int count(Status s) => store.items.where((i) => i.status == s).length;
            return ListView(padding: const EdgeInsets.all(20), children: [
              Text('${store.items.length} reports: ${count(Status.available)} available, ${count(Status.claimed)} claimed, ${count(Status.returned)} returned', style: type(17, 600)),
              const SizedBox(height: 12),
              chips(['all', for (final s in Status.values) s.name], filter, (v) => setState(() => filter = v)),
              const SizedBox(height: 12),
              for (final i in store.items.where((i) => filter == 'all' || i.status.name == filter)) ItemCard(i),
            ]);
          },
        ),
      );
}
