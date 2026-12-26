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
    if (mounted) toast(context, error ?? done, icon: error == null ? Icons.check_circle_rounded : Icons.error_outline);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Account settings')),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
          Center(child: avatar(store.userName, 86)),
          const SizedBox(height: 10),
          Center(child: Text(store.email, style: type(14, 500, muted))),
          const SizedBox(height: 20),
          Panel(
            child: Form(
              key: nameForm,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Profile', style: heading(18)),
                const SizedBox(height: 14),
                field(name, 'Full name', icon: Icons.person_outline_rounded),
                FilledButton(onPressed: () => save(nameForm, () => store.rename(name.text.trim()), 'Name saved'), child: const Text('Save name')),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Panel(
            child: Form(
              key: passForm,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Change password', style: heading(18)),
                const SizedBox(height: 14),
                field(old, 'Current password', secret: true, icon: Icons.lock_outline_rounded),
                field(fresh, 'New password', secret: true, icon: Icons.lock_reset_rounded, check: (v) => (v ?? '').length >= 6 ? null : 'Use at least 6 characters'),
                FilledButton(onPressed: () => save(passForm, () => store.changePassword(old.text, fresh.text), 'Password changed'), child: const Text('Change password')),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ListenableBuilder(
              listenable: store,
              builder: (_, __) => Column(children: [
                SwitchListTile(value: store.dark, onChanged: (_) => store.toggleDark(), title: Text('Dark mode', style: type(15, 600)), secondary: Icon(Icons.dark_mode_outlined, color: pine)),
                SwitchListTile(
                  value: store.customIcons,
                  onChanged: store.toggleCustomIcons,
                  title: Text('Custom illustrated icons', style: type(15, 600)),
                  subtitle: Text(store.customIcons ? 'Using custom Findly icon pack' : 'Using classic Material icons', style: type(12.5, 400, muted)),
                  secondary: Icon(Icons.palette_outlined, color: pine),
                ),
                SwitchListTile(value: store.claimAlerts, onChanged: store.toggleClaimAlerts, title: Text('Claim notifications', style: type(15, 600)), secondary: Icon(Icons.notifications_outlined, color: pine)),
                SwitchListTile(value: store.matchAlerts, onChanged: store.toggleMatchAlerts, title: Text('Smart match alerts', style: type(15, 600)), secondary: Icon(Icons.auto_awesome_outlined, color: pine)),
              ]),
            ),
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
  String filter = 'All';

  Widget statCard(String label, int value, IconData icon, Color color) => Expanded(
        child: Panel(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 20)),
            const SizedBox(height: 10),
            Text('$value', style: heading(24)),
            Text(label, style: type(12.5, 500, muted)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Admin dashboard')),
        body: ListenableBuilder(
          listenable: store,
          builder: (_, __) {
            final items = store.items;
            int count(Status s) => items.where((i) => i.status == s).length;
            final rate = items.isEmpty ? 0 : (count(Status.returned) * 100 / items.length).round();
            final perCat = {for (final c in categories) c: items.where((i) => i.category == c).length}..removeWhere((_, v) => v == 0);
            final maxCat = perCat.values.fold(1, (a, b) => a > b ? a : b);
            final perLoc = {for (final l in locations) l: items.where((i) => i.location == l).length}..removeWhere((_, v) => v == 0);
            final hotspots = perLoc.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
            final flagged = items.where((i) => i.flags.isNotEmpty).toList();
            final users = {for (final i in items) i.owner}.length;
            final list = items.where((i) => switch (filter) {
                  'Open' => i.status == Status.available,
                  'Pending' => i.status == Status.claimed,
                  'Returned' => i.status == Status.returned,
                  'Flagged' => i.flags.isNotEmpty,
                  _ => true,
                }).toList();
            return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
              FadeIn(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(gradient: pineGradient, borderRadius: BorderRadius.circular(24)),
                  child: Row(children: [
                    SizedBox(
                      width: 78,
                      height: 78,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: rate / 100),
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => Stack(fit: StackFit.expand, children: [
                          CircularProgressIndicator(value: v, strokeWidth: 8, backgroundColor: Colors.white.withValues(alpha: .15), color: ochre, strokeCap: StrokeCap.round),
                          Center(child: Text('${(v * 100).round()}%', style: heading(18, onPine))),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Return rate', style: heading(20, onPine)),
                      Text('${count(Status.returned)} of ${items.length} reports reunited with owners · $users active users', style: type(13.5, 400, onPine.withValues(alpha: .8))),
                    ])),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                statCard('Open', count(Status.available), Icons.radio_button_checked, pine),
                const SizedBox(width: 10),
                statCard('Pending', count(Status.claimed), Icons.hourglass_top_rounded, ochre),
                const SizedBox(width: 10),
                statCard('Flagged', flagged.length, Icons.flag_outlined, brick),
              ]),
              sectionTitle('Reports by category'),
              Panel(
                child: Column(children: [
                  for (final e in perCat.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        categoryGlyph(e.key, size: store.customIcons ? 24 : 18, color: categoryTints[e.key]),
                        const SizedBox(width: 8),
                        SizedBox(width: 86, child: Text(e.key, style: type(13.5, 600))),
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: e.value / maxCat),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, __) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(value: v, minHeight: 12, backgroundColor: sage, color: categoryTints[e.key]),
                            ),
                          ),
                        ),
                        SizedBox(width: 30, child: Text('${e.value}', textAlign: TextAlign.right, style: type(13.5, 700))),
                      ]),
                    ),
                ]),
              ),
              sectionTitle('Hotspots'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (n, e) in hotspots.take(6).indexed)
                  pill('${n == 0 ? '🔥 ' : ''}${e.key} · ${e.value}', n == 0 ? brick.withValues(alpha: .12) : sage, n == 0 ? brick : pine, icon: Icons.place_outlined),
              ]),
              if (flagged.isNotEmpty) ...[
                sectionTitle('Needs review'),
                for (final i in flagged)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Panel(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        thumb(i, 52, radius: 12),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(i.name, style: type(15, 650)),
                          Text('${i.flags.length} report${i.flags.length == 1 ? '' : 's'} · by ${i.who}', style: type(12.5, 500, brick)),
                        ])),
                        IconButton(tooltip: 'Dismiss', onPressed: () => attempt(context, () => store.clearFlags(i)), icon: Icon(Icons.check_circle_outline, color: pine)),
                        IconButton(tooltip: 'Delete', onPressed: () => attempt(context, () => store.remove(i)), icon: Icon(Icons.delete_outline, color: brick)),
                      ]),
                    ),
                  ),
              ],
              sectionTitle('All reports'),
              chips(const ['All', 'Open', 'Pending', 'Returned', 'Flagged'], filter, (v) => setState(() => filter = v), scroll: true),
              const SizedBox(height: 14),
              if (list.isEmpty) empty('no_results', 'Nothing in this view'),
              for (final (n, i) in list.indexed) ItemCard(i, index: n, hero: 'admin'),
            ]);
          },
        ),
      );
}
