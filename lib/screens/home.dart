import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'account.dart';
import 'auth.dart';
import 'extras.dart';
import 'report.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0, formId = 0;
  String side = 'All', category = 'All', query = '';

  List<Widget> browse(bool search) {
    final q = query.toLowerCase();
    final list = store.items.where((i) => search
        ? (category == 'All' || i.category == category) && '${i.name} ${i.category} ${i.place}'.toLowerCase().contains(q)
        : side == 'All' || i.lost == (side == 'Lost'));
    return [
      if (search) ...[
        TextFormField(initialValue: query, onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(hintText: 'Name, category or location', prefixIcon: Icon(Icons.search))),
        const SizedBox(height: 12),
        chips(['All', ...categories], category, (v) => setState(() => category = v)),
        TextButton.icon(onPressed: () => open(context, const PhotoSearchScreen()), icon: const Icon(Icons.image_search), label: const Text('Search by photo')),
      ] else
        chips(const ['All', 'Lost', 'Found'], side, (v) => setState(() => side = v)),
      const SizedBox(height: 16),
      if (store.loading) const Center(child: CircularProgressIndicator()),
      if (store.feedError != null) Text(store.feedError!, style: type(16, 600, brick)),
      if (list.isEmpty && !store.loading && store.feedError == null) empty(search ? 'no_results' : 'empty', 'No items match. Try another filter.'),
      for (final i in list) ItemCard(i),
    ];
  }

  List<Widget> reports() {
    final list = store.items.where((i) => store.mine(i) || i.claimedBy == store.email).toList();
    return [
      if (list.isEmpty) empty('no_reports', 'Your reports and claims will show here.'),
      for (final i in list) ItemCard(i),
    ];
  }

  List<Widget> profile() => [
        const CircleAvatar(radius: 42, backgroundColor: sage, child: Icon(Icons.person, size: 44, color: pine)),
        const SizedBox(height: 12),
        Text(store.userName, textAlign: TextAlign.center, style: heading(24)),
        Text(store.email, textAlign: TextAlign.center, style: type(16)),
        const SizedBox(height: 28),
        OutlinedButton.icon(onPressed: () => open(context, const SettingsScreen()), icon: const Icon(Icons.settings_outlined), label: const Text('Account settings')),
        if (store.admin) OutlinedButton.icon(onPressed: () => open(context, const AdminScreen()), icon: const Icon(Icons.admin_panel_settings_outlined), label: const Text('Admin panel')),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            await store.signOut();
            if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);
          },
          child: const Text('Log out'),
        ),
        const SizedBox(height: 40),
        Text('Findly Campus\nDeveloped by Sana Fatima', textAlign: TextAlign.center, style: type(15, 500, pine)),
      ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(['Findly Campus', 'Search', 'Report an item', 'My reports', 'Profile'][tab]), actions: [
          ListenableBuilder(
            listenable: store,
            builder: (_, __) {
              final n = alerts().length;
              return IconButton(
                tooltip: 'Alerts',
                onPressed: () => open(context, const AlertsScreen()),
                icon: Badge(isLabelVisible: n > 0, label: Text('$n'), child: const Icon(Icons.notifications_outlined)),
              );
            },
          ),
        ]),
        body: IndexedStack(index: tab == 2 ? 1 : 0, children: [
          ListenableBuilder(
            listenable: store,
            builder: (_, __) => ListView(
              key: ValueKey(tab),
              padding: const EdgeInsets.all(20),
              children: tab == 3 ? reports() : (tab == 4 ? profile() : browse(tab == 1)),
            ),
          ),
          ReportForm(
            key: ValueKey(formId),
            onDone: () => setState(() {
              formId++;
              tab = 3;
            }),
          ),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          backgroundColor: Colors.white,
          indicatorColor: sage,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
            const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            const NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Report'),
            NavigationDestination(
              icon: ListenableBuilder(
                listenable: store,
                builder: (_, __) {
                  final n = store.items.where((i) => store.mine(i) && i.status == Status.claimed).length;
                  return Badge(isLabelVisible: n > 0, label: Text('$n'), child: const Icon(Icons.list_alt));
                },
              ),
              label: 'My reports',
            ),
            const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      );
}
