import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'account.dart';
import 'details.dart';
import 'extras.dart';
import 'onboarding.dart';
import 'report.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  // home
  String side = 'All';
  // search
  String category = 'All', location = 'All', status = 'Open', sort = 'Newest', searchSide = 'All', query = '';
  bool urgentOnly = false, rewardOnly = false;
  final searchCtl = TextEditingController();
  // activity
  String activity = 'Posted';

  @override
  void dispose() {
    searchCtl.dispose();
    super.dispose();
  }

  String get greeting {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  void openReport({bool? lost}) => open(context, ReportScreen(initialLost: lost)).then((posted) {
        if (posted == true && mounted) setState(() => tab = 2);
      });

  // ---------------- HOME ----------------
  Widget stat(String value, String label, IconData icon) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withValues(alpha: .12))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: onPine.withValues(alpha: .8), size: 20),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: double.parse(value)),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text(v.round().toString(), style: heading(24, onPine)),
            ),
            Text(label, style: type(12.5, 500, onPine.withValues(alpha: .75))),
          ]),
        ),
      );

  List<Widget> home() {
    final activeItems = store.items.where((i) => i.status != Status.returned);
    final lost = activeItems.where((i) => i.lost).length, found = activeItems.where((i) => !i.lost).length;
    final returned = store.items.where((i) => i.status == Status.returned).length;
    final feed = store.items.where((i) => side == 'All' || i.lost == (side == 'Lost')).toList();
    final recent = store.items.where((i) => !i.lost && i.status == Status.available).take(8).toList();
    final matches = <(Item, int)>[];
    for (final m in store.items.where((i) => store.mine(i) && i.status == Status.available)) {
      for (final x in store.matchesFor(m)) {
        if (!store.mine(x.$1) && !matches.any((y) => y.$1.id == x.$1.id)) matches.add(x);
      }
    }
    matches.sort((a, b) => b.$2.compareTo(a.$2));
    final counts = {for (final c in categories) c: store.items.where((i) => i.category == c && i.status != Status.returned).length};

    return [
      // Hero header
      FadeIn(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: BoxDecoration(
              gradient: pineGradient,
              borderRadius: BorderRadius.circular(28),
              boxShadow: softShadow,
              image: const DecorationImage(
                image: AssetImage('assets/images/hero_banner.png'),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF15362A).withValues(alpha: .72),
                    const Color(0xFF15362A).withValues(alpha: .28),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$greeting,', style: type(15, 500, onPine.withValues(alpha: .88))),
                Text('${store.userName.split(' ').first} 👋', style: heading(28, onPine)),
                const SizedBox(height: 4),
                Text('Here\'s what\'s happening on campus today.', style: type(14, 400, onPine.withValues(alpha: .85))),
                const SizedBox(height: 18),
                Row(children: [
                  stat('$lost', 'Still lost', Icons.search_rounded),
                  const SizedBox(width: 10),
                  stat('$found', 'Found items', Icons.inventory_2_outlined),
                  const SizedBox(width: 10),
                  stat('$returned', 'Reunited', Icons.favorite_border_rounded),
                ]),
              ]),
            ),
          ),
        ),
      ),
      // Quick actions
      const SizedBox(height: 16),
      FadeIn(
        index: 1,
        child: Row(children: [
          Expanded(child: quick('I lost something', true, brick, () => openReport(lost: true))),
          const SizedBox(width: 12),
          Expanded(child: quick('I found something', false, pine, () => openReport(lost: false))),
        ]),
      ),
      if (matches.isNotEmpty) ...[
        sectionTitle('✨ Possible matches for you', action: 'See all', onAction: () => setState(() => tab = 2)),
        for (final (i, (item, score)) in matches.take(2).indexed) ItemCard(item, index: i, match: score, hero: 'match'),
      ],
      sectionTitle('Browse by category'),
      SizedBox(
        height: 104,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final (i, c) in categories.indexed)
            FadeIn(
              index: i,
              child: Pressable(
                onTap: () => setState(() {
                  category = c;
                  tab = 1;
                }),
                child: Container(
                  width: 84,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                          color: (categoryTints[c] ?? pine).withValues(alpha: store.dark ? .25 : .12),
                          borderRadius: BorderRadius.circular(20)),
                      child: Stack(children: [
                        Center(child: categoryGlyph(c, size: store.customIcons ? 40 : 28, color: categoryTints[c])),
                        if (counts[c]! > 0)
                          Positioned(right: 4, top: 4, child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(10)),
                            child: Text('${counts[c]}', style: type(11, 700, categoryTints[c])),
                          )),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    Text(c, maxLines: 1, overflow: TextOverflow.ellipsis, style: type(12.5, 600)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 6),
      Panel(
        onTap: () => open(context, const LocationsScreen()),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Container(color: sage, child: art('campus_map', 70))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Explore the campus map', style: heading(16.5)),
              const SizedBox(height: 2),
              Text('See items reported at the library, labs, cafeteria and more.', style: type(13.5, 400, muted)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: muted),
        ]),
      ),
      if (recent.isNotEmpty) ...[
        sectionTitle('Recently found', action: 'View all', onAction: () => setState(() => side = 'Found')),
        SizedBox(height: 222, child: ListView(scrollDirection: Axis.horizontal, children: [for (final i in recent) MiniCard(i)])),
      ],
      sectionTitle('Campus feed'),
      Segmented(const ['All', 'Lost', 'Found'], side, (v) => setState(() => side = v), colors: {'Lost': brick, 'Found': pine}),
      const SizedBox(height: 16),
      ...status_(feed, 'empty', 'Nothing here yet', 'Be the first to post a report.'),
    ];
  }

  Widget quick(String text, bool lost, Color color, VoidCallback onTap) => Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(22), boxShadow: softShadow, border: store.dark ? Border.all(color: line) : null),
          child: Row(children: [
            Container(
              padding: EdgeInsets.all(store.customIcons ? 6 : 9),
              decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
              child: actionGlyph(lost, size: store.customIcons ? 28 : 22, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: type(13.5, 650))),
          ]),
        ),
      );

  List<Widget> status_(List<Item> list, String img, String title, String sub, {Map<String, int>? scores}) => [
        if (store.loading) ...[for (var i = 0; i < 3; i++) const Skeleton()],
        if (store.feedError != null) Panel(child: Text(store.feedError!, style: type(15, 600, brick))),
        if (list.isEmpty && !store.loading && store.feedError == null) empty(img, title, sub),
        for (final (n, i) in list.indexed) ItemCard(i, index: n, match: scores?[i.id]),
      ];

  // ---------------- SEARCH ----------------
  List<Widget> search() {
    final q = query.toLowerCase().trim();
    final list = store.items.where((i) {
      if (searchSide == 'Lost' && !i.lost) return false;
      if (searchSide == 'Found' && i.lost) return false;
      if (category != 'All' && i.category != category) return false;
      if (location != 'All' && i.location != location) return false;
      if (status == 'Open' && i.status == Status.returned) return false;
      if (status == 'Returned' && i.status != Status.returned) return false;
      if (urgentOnly && !i.urgent) return false;
      if (rewardOnly && i.reward <= 0) return false;
      return q.isEmpty || '${i.name} ${i.category} ${i.place} ${i.location} ${i.details}'.toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) => switch (sort) {
          'Oldest' => a.date.compareTo(b.date),
          'Reward' => b.reward.compareTo(a.reward),
          _ => b.date.compareTo(a.date),
        });
    final active = [category, location, searchSide].where((x) => x != 'All').length +
        (status != 'Open' ? 1 : 0) +
        (sort != 'Newest' ? 1 : 0) +
        (urgentOnly ? 1 : 0) +
        (rewardOnly ? 1 : 0);
    return [
      Row(children: [
        Expanded(
          child: TextField(
            controller: searchCtl,
            onChanged: (v) => setState(() => query = v),
            style: type(16, 500),
            decoration: InputDecoration(
              hintText: 'Search items, places, details…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty ? null : IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(() { searchCtl.clear(); query = ''; })),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Badge(
          isLabelVisible: active > 0,
          label: Text('$active'),
          backgroundColor: brick,
          child: IconButton.filled(
            style: IconButton.styleFrom(minimumSize: const Size(56, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            onPressed: filters,
            icon: const Icon(Icons.tune_rounded),
          ),
        ),
      ]),
      const SizedBox(height: 14),
      chips(['All', ...categories], category, (v) => setState(() => category = v), icons: categoryIcons, customCategoryIcons: true, scroll: true),
      const SizedBox(height: 12),
      Panel(
        onTap: () => open(context, const PhotoSearchScreen()),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: ochre.withValues(alpha: .15), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.image_search_rounded, color: ochre)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Search with a photo', style: type(15.5, 650)),
            Text('Upload a picture and we\'ll find visually similar items', style: type(13, 400, muted)),
          ])),
          Icon(Icons.chevron_right_rounded, color: muted),
        ]),
      ),
      const SizedBox(height: 18),
      Text('${list.length} result${list.length == 1 ? '' : 's'}', style: type(14, 600, muted)),
      const SizedBox(height: 10),
      ...status_(list, 'no_results', 'No items match', 'Try another keyword or clear some filters.'),
    ];
  }

  void filters() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => StatefulBuilder(
          builder: (ctx, set) {
            void pick(void Function() f) {
              set(f);
              setState(() {});
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('Filters', style: heading(24))),
                    TextButton(
                        onPressed: () => pick(() {
                              category = location = searchSide = 'All';
                              status = 'Open';
                              sort = 'Newest';
                              urgentOnly = rewardOnly = false;
                            }),
                        child: const Text('Reset')),
                  ]),
                  const SizedBox(height: 12),
                  Text('Report type', style: type(14, 700, muted)),
                  const SizedBox(height: 8),
                  chips(const ['All', 'Lost', 'Found'], searchSide, (v) => pick(() => searchSide = v)),
                  const SizedBox(height: 18),
                  Text('Sort by', style: type(14, 700, muted)),
                  const SizedBox(height: 8),
                  chips(const ['Newest', 'Oldest', 'Reward'], sort, (v) => pick(() => sort = v)),
                  const SizedBox(height: 18),
                  Text('Status', style: type(14, 700, muted)),
                  const SizedBox(height: 8),
                  chips(const ['Open', 'Returned', 'Everything'], status, (v) => pick(() => status = v)),
                  const SizedBox(height: 18),
                  Text('Location', style: type(14, 700, muted)),
                  const SizedBox(height: 8),
                  chips(['All', ...locations], location, (v) => pick(() => location = v)),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: urgentOnly,
                    onChanged: (v) => pick(() => urgentOnly = v),
                    title: Text('Urgent reports only', style: type(15, 600)),
                    secondary: Icon(Icons.bolt_rounded, color: brick),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: rewardOnly,
                    onChanged: (v) => pick(() => rewardOnly = v),
                    title: Text('With reward only', style: type(15, 600)),
                    secondary: const Icon(Icons.card_giftcard_rounded, color: ochre),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Show results')),
                ]),
              ),
            );
          },
        ),
      );

  // ---------------- ACTIVITY ----------------
  List<Widget> activityTab() {
    final posted = store.items.where(store.mine).toList();
    final claims = store.items.where((i) => i.claimedBy == store.email || i.rejected == store.email).toList();
    final saved = store.items.where((i) => store.bookmarks.contains(i.id)).toList();
    final chatItems = store.items.where(store.canChat).toList();
    final list = switch (activity) { 'Claims' => claims, 'Saved' => saved, _ => posted };
    final pending = posted.where((i) => i.status == Status.claimed).length;
    return [
      Segmented(const ['Posted', 'Claims', 'Chats', 'Saved'], activity, (v) => setState(() => activity = v)),
      const SizedBox(height: 16),
      if (activity == 'Chats') ...[
        if (chatItems.isEmpty)
          empty('chat_empty', 'No conversations yet', 'Chats open automatically once an item is claimed.')
        else
          for (final (n, i) in chatItems.indexed) ...[
            FadeIn(
              index: n,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  padding: const EdgeInsets.all(14),
                  onTap: () => open(context, ChatScreen(i)),
                  child: Row(children: [
                    thumb(i, 58, radius: 14),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(store.mine(i) ? store.nameOf(i.claimedBy) : i.who, maxLines: 1, overflow: TextOverflow.ellipsis, style: heading(16))),
                          Text(
                            store.chats[i.id]?.isNotEmpty == true ? ago(store.chats[i.id]!.last.at) : ago(i.claimedAt ?? i.created),
                            style: type(12, 500, muted),
                          ),
                        ]),
                        Text(i.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: type(13, 600, pine)),
                        const SizedBox(height: 3),
                        Text(
                          store.chats[i.id]?.isNotEmpty == true ? store.chats[i.id]!.last.text : 'Tap to coordinate campus handover…',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type(13.5, 400, muted),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right_rounded, color: muted),
                  ]),
                ),
              ),
            ),
          ],
      ] else ...[
      if (activity == 'Posted' && pending > 0)
        FadeIn(
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: ochre.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const Icon(Icons.notifications_active_outlined, color: ochre),
              const SizedBox(width: 10),
              Expanded(child: Text('$pending claim${pending == 1 ? '' : 's'} waiting for your review', style: type(14.5, 650, ochre))),
            ]),
          ),
        ),
      if (activity == 'Posted')
        for (final i in posted.where((i) => i.status == Status.available))
          for (final (n, (m, s)) in store.matchesFor(i).where((m) => !store.mine(m.$1)).take(1).indexed) ...[
            Text('Match for "${i.name}"', style: type(13.5, 650, muted)),
            const SizedBox(height: 6),
            ItemCard(m, index: n, match: s, hero: 'match-${i.id}'),
          ],
      if (list.isEmpty)
        switch (activity) {
          'Claims' => empty('claim', 'No claims yet', 'When you claim an item it will appear here.'),
          'Saved' => empty('saved_empty', 'Nothing saved', 'Tap the bookmark on any item to keep an eye on it.'),
          _ => empty('no_reports', 'No reports yet', 'Lost or found something? Tap + to post it.'),
        },
      for (final (n, i) in list.indexed) ItemCard(i, index: n),
      ],
    ];
  }

  // ---------------- PROFILE ----------------
  Widget tile(IconData icon, String text, {String? sub, VoidCallback? onTap, Widget? trailing, Color? color}) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(color: (color ?? pine).withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color ?? pine, size: 21),
        ),
        title: Text(text, style: type(15.5, 600, color == brick ? brick : ink)),
        subtitle: sub == null ? null : Text(sub, style: type(13, 400, muted)),
        trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: muted),
      );

  List<Widget> profile() {
    final karma = store.karmaOf(store.email);
    final badges = store.badgesOf(store.email);
    final board = store.leaderboard();
    final rank = board.indexWhere((e) => e.$1 == store.email) + 1;
    final posts = store.items.where(store.mine).length;
    return [
      FadeIn(
        child: Panel(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(children: [
              avatar(store.userName, 68),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(store.userName, style: heading(22)),
                  Text(store.email, style: type(14, 400, muted)),
                  const SizedBox(height: 6),
                  if (store.admin) pill('Admin', brick.withValues(alpha: .12), brick, icon: Icons.shield_outlined) else pill('Student', sage, pine, icon: Icons.school_outlined),
                ]),
              ),
            ]),
            const SizedBox(height: 18),
            Row(children: [
              for (final (v, l) in [('$karma', 'Karma'), ('#$rank', 'Rank'), ('$posts', 'Reports'), ('${store.returnedBy(store.email)}', 'Returned')])
                Expanded(child: Column(children: [Text(v, style: heading(21, pine)), Text(l, style: type(12.5, 500, muted))])),
            ]),
          ]),
        ),
      ),
      sectionTitle('Badges', action: 'Leaderboard', onAction: () => open(context, const LeaderboardScreen())),
      if (badges.isEmpty)
        Text('Post a report or return an item to earn your first badge.', style: type(14, 400, muted))
      else
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final (i, b) in badges.indexed)
            FadeIn(
              index: i,
              child: Tooltip(
                message: b.hint,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16), boxShadow: softShadow, border: Border.all(color: ochre.withValues(alpha: .3))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [Text(b.emoji, style: const TextStyle(fontSize: 18)), const SizedBox(width: 6), Text(b.name, style: type(13.5, 650))]),
                ),
              ),
            ),
        ]),
      const SizedBox(height: 18),
      Panel(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Column(children: [
          tile(Icons.emoji_events_outlined, 'Leaderboard', sub: 'See the campus heroes', color: ochre, onTap: () => open(context, const LeaderboardScreen())),
          tile(Icons.chat_bubble_outline_rounded, 'Messages', sub: '${store.items.where(store.canChat).length} active handover chat${store.items.where(store.canChat).length == 1 ? '' : 's'}', onTap: () => setState(() { tab = 2; activity = 'Chats'; })),
          tile(Icons.bookmark_outline_rounded, 'Saved items', sub: '${store.bookmarks.length} saved', onTap: () => setState(() { tab = 2; activity = 'Saved'; })),
          tile(Icons.map_outlined, 'Campus map', sub: 'Browse items by location', onTap: () => open(context, const LocationsScreen())),
          tile(store.dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined, 'Dark mode',
              trailing: Switch(value: store.dark, onChanged: (_) => store.toggleDark()), onTap: store.toggleDark),
          tile(Icons.palette_outlined, 'Custom icons',
              sub: store.customIcons ? 'Illustrated Findly icons' : 'Classic Material icons',
              trailing: Switch(value: store.customIcons, onChanged: store.toggleCustomIcons),
              onTap: () => store.toggleCustomIcons(!store.customIcons)),
          tile(Icons.manage_accounts_outlined, 'Account settings', onTap: () => open(context, const SettingsScreen())),
          if (store.admin) tile(Icons.admin_panel_settings_outlined, 'Admin dashboard', sub: 'Stats, flagged posts, moderation', color: brick, onTap: () => open(context, const AdminScreen())),
          tile(Icons.help_outline_rounded, 'How it works', onTap: () => open(context, const HelpScreen())),
        ]),
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: brick, side: BorderSide(color: brick.withValues(alpha: .4))),
        onPressed: () async {
          await store.signOut();
          if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const OnboardingScreen()), (_) => false);
        },
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Log out'),
      ),
      const SizedBox(height: 28),
      Center(child: Text('Findly Campus · v2.0', style: type(13, 600, muted))),
      Center(child: Text('Developed by Zainab Fatima', style: type(13, 500, pine))),
      const SizedBox(height: 12),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        appBar: tab == 0
            ? null
            : AppBar(title: Text(['', 'Search', 'My activity', 'Profile'][tab]), actions: [bell(), const SizedBox(width: 8)]),
        body: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: store,
            builder: (_, __) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero).animate(anim),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(tab),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                children: [
                  if (tab == 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(gradient: pineGradient, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.travel_explore_rounded, color: onPine, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text('Findly', style: heading(24)),
                        const Spacer(),
                        bell(),
                        GestureDetector(onTap: () => setState(() => tab = 3), child: avatar(store.userName, 40)),
                      ]),
                    ),
                  ...switch (tab) { 1 => search(), 2 => activityTab(), 3 => profile(), _ => home() },
                ],
              ),
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Pressable(
            onTap: openReport,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: pineGradient,
                shape: BoxShape.circle,
                border: Border.all(color: paper, width: 4),
                boxShadow: [BoxShadow(color: const Color(0xFF1F4D3A).withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: const Icon(Icons.add_rounded, color: onPine, size: 30),
            ),
          ),
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: store,
          builder: (_, __) {
            final pending = store.items.where((i) => store.mine(i) && i.status == Status.claimed).length;
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              height: 70,
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: line),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: store.dark ? .4 : .08), blurRadius: 24, offset: const Offset(0, 8))],
              ),
              child: SafeArea(
                top: false,
                child: Row(children: [
                  navItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                  navItem(1, Icons.search_rounded, Icons.manage_search_rounded, 'Search'),
                  const SizedBox(width: 72),
                  navItem(2, Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Activity', badge: pending),
                  navItem(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
                ]),
              ),
            );
          },
        ),
      );

  Widget navItem(int i, IconData icon, IconData active, String label, {int badge = 0}) {
    final on = tab == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => tab = i),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(horizontal: on ? 16 : 0, vertical: 4),
            decoration: BoxDecoration(color: on ? sage : Colors.transparent, borderRadius: BorderRadius.circular(14)),
            child: Badge(isLabelVisible: badge > 0, label: Text('$badge'), backgroundColor: brick, child: Icon(on ? active : icon, color: on ? pine : muted, size: 24)),
          ),
          const SizedBox(height: 3),
          Text(label, style: type(11.5, on ? 700 : 500, on ? pine : muted)),
        ]),
      ),
    );
  }

  Widget bell() => ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          final n = alerts().where((a) => !store.seen.contains(a.key)).length;
          return IconButton(
            tooltip: 'Notifications',
            onPressed: () => open(context, const AlertsScreen()),
            icon: Badge(isLabelVisible: n > 0, label: Text('$n'), backgroundColor: brick, child: Icon(Icons.notifications_none_rounded, color: ink)),
          );
        },
      );
}

/// Shimmering placeholder card while loading.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key});
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: .45, end: 1.0).animate(c),
        child: Container(
          height: 116,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Container(width: 92, decoration: BoxDecoration(color: sage, borderRadius: BorderRadius.circular(16))),
            const SizedBox(width: 14),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(height: 14, width: 140, color: sage),
              const SizedBox(height: 10),
              Container(height: 12, width: 100, color: sage),
            ])),
          ]),
        ),
      );
}
