import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'details.dart';
import 'report.dart';

// ---------------- ALERTS ----------------

class AlertItem {
  const AlertItem({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.item,
    required this.at,
  });
  final String key, title, subtitle;
  final IconData icon;
  final Color color;
  final Item item;
  final DateTime at;
}

List<AlertItem> alerts() {
  final waiting = store.items.where((i) => store.mine(i) && i.status == Status.available).toList();
  final list = <AlertItem>[];
  for (final i in store.items) {
    if (store.claimAlerts) {
      if (store.mine(i) && i.status == Status.claimed) {
        list.add(AlertItem(
          key: 'claim:${i.id}:${i.claimedBy}',
          title: i.lost ? 'Someone found your item!' : 'New claim on your report',
          subtitle: '${store.nameOf(i.claimedBy)} responded to "${i.name}"',
          icon: Icons.verified_user_outlined,
          color: ochre,
          item: i,
          at: i.claimedAt ?? i.created,
        ));
      }
      if (i.claimedBy == store.email && i.status == Status.returned) {
        list.add(AlertItem(
          key: 'approved:${i.id}',
          title: 'Handover confirmed',
          subtitle: '"${i.name}" has been marked as returned',
          icon: Icons.verified_rounded,
          color: pine,
          item: i,
          at: i.returnedAt ?? i.created,
        ));
      }
      if (i.rejected == store.email && i.claimedBy != store.email) {
        list.add(AlertItem(
          key: 'rejected:${i.id}',
          title: 'Claim not approved',
          subtitle: 'The reporter did not approve your claim for "${i.name}"',
          icon: Icons.cancel_outlined,
          color: brick,
          item: i,
          at: i.created,
        ));
      }
      if (store.admin && i.flags.isNotEmpty) {
        list.add(AlertItem(
          key: 'flag:${i.id}:${i.flags.length}',
          title: 'Report flagged for review',
          subtitle: '"${i.name}" has ${i.flags.length} flag${i.flags.length == 1 ? '' : 's'}',
          icon: Icons.flag_outlined,
          color: brick,
          item: i,
          at: i.created,
        ));
      }
    }
    if (store.matchAlerts && !store.mine(i) && i.status == Status.available) {
      var best = 0;
      Item? matched;
      for (final m in waiting) {
        final s = matchScore(m, i);
        if (s >= 40 && s > best) {
          best = s;
          matched = m;
        }
      }
      if (matched != null) {
        list.add(AlertItem(
          key: 'match:${matched.id}:${i.id}',
          title: '$best% match for "${matched.name}"',
          subtitle: '${i.lost ? 'Lost' : 'Found'} at ${i.location} · ${i.name}',
          icon: Icons.auto_awesome_rounded,
          color: ochre,
          item: i,
          at: i.created,
        ));
      }
    }
  }
  list.sort((a, b) => b.at.compareTo(a.at));
  return list;
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          final list = alerts();
          final unread = list.where((a) => !store.seen.contains(a.key)).length;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Notifications'),
              actions: [
                if (unread > 0)
                  TextButton(
                    onPressed: () => store.markAllSeen(list.map((a) => a.key)),
                    child: const Text('Mark all read'),
                  ),
                const SizedBox(width: 8),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                if (list.isEmpty)
                  empty('no_reports', 'You\'re all caught up', 'Claim updates and smart matches will show up here.'),
                for (final (n, a) in list.indexed)
                  FadeIn(
                    index: n,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Panel(
                        padding: const EdgeInsets.all(14),
                        onTap: () {
                          store.markSeen(a.key);
                          open(context, DetailsScreen(a.item, hero: 'alert-${a.key}'));
                        },
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: a.color.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
                            child: Icon(a.icon, color: a.color, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(child: Text(a.title, style: type(15, 650))),
                                if (!store.seen.contains(a.key))
                                  Container(width: 8, height: 8, decoration: BoxDecoration(color: brick, shape: BoxShape.circle)),
                              ]),
                              const SizedBox(height: 3),
                              Text(a.subtitle, style: type(13.5, 400, muted)),
                              const SizedBox(height: 6),
                              Text(ago(a.at), style: type(12, 500, muted)),
                            ]),
                          ),
                          const SizedBox(width: 10),
                          Hero(tag: 'alert-${a.key}', child: thumb(a.item, 54, radius: 12)),
                        ]),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
}

// ---------------- CAMPUS LOCATIONS / MAP ----------------

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});
  @override
  State<LocationsScreen> createState() => _LocationsState();
}

class _LocationsState extends State<LocationsScreen> {
  String selected = 'All';
  String side = 'All';

  static const locationIcons = <String, IconData>{
    'Library': Icons.local_library_outlined,
    'Cafeteria': Icons.restaurant_outlined,
    'Block A': Icons.apartment_outlined,
    'Block B': Icons.business_outlined,
    'Block C': Icons.domain_outlined,
    'Labs': Icons.computer_outlined,
    'Auditorium': Icons.theater_comedy_outlined,
    'Mosque': Icons.mosque_outlined,
    'Sports ground': Icons.sports_soccer_outlined,
    'Parking': Icons.local_parking_outlined,
    'Hostel': Icons.bed_outlined,
    'Other': Icons.place_outlined,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Campus map')),
        body: ListenableBuilder(
          listenable: store,
          builder: (_, __) {
            final openItems = store.items.where((i) => i.status != Status.returned).toList();
            final counts = {for (final l in locations) l: openItems.where((i) => i.location == l).length};
            final sorted = [...locations]..sort((a, b) => counts[b]!.compareTo(counts[a]!));
            final filtered = store.items.where((i) {
              if (selected != 'All' && i.location != selected) return false;
              if (side == 'Lost' && !i.lost) return false;
              if (side == 'Found' && i.lost) return false;
              return true;
            }).toList();
            final topSpot = sorted.first;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                FadeIn(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: pineGradient,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: softShadow,
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Container(color: sage, padding: const EdgeInsets.all(4), child: art('campus_map', 84)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            pill('Live campus zones', Colors.white.withValues(alpha: .16), onPine, icon: Icons.map_outlined),
                            const SizedBox(height: 8),
                            Text('${openItems.length} active reports', style: heading(22, onPine)),
                            const SizedBox(height: 2),
                            Text(
                              counts[topSpot]! > 0 ? 'Busiest zone: $topSpot (${counts[topSpot]})' : 'Select a campus zone below',
                              style: type(13.5, 400, onPine.withValues(alpha: .8)),
                            ),
                          ]),
                        ),
                      ]),
                    ]),
                  ),
                ),
                sectionTitle('Campus zones', action: selected == 'All' ? null : 'Show all', onAction: () => setState(() => selected = 'All')),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.25,
                  ),
                  itemCount: sorted.length,
                  itemBuilder: (_, idx) {
                    final loc = sorted[idx];
                    final count = counts[loc]!;
                    final active = selected == loc;
                    return Pressable(
                      onTap: () => setState(() => selected = active ? 'All' : loc),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? pine : card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: active ? pine : line),
                          boxShadow: softShadow,
                        ),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: active ? Colors.white.withValues(alpha: .18) : sage,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              locationIcons[loc] ?? Icons.place_outlined,
                              size: 18,
                              color: active ? (store.dark ? pineDeep : onPine) : pine,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(loc, maxLines: 1, overflow: TextOverflow.ellipsis, style: type(14, 650, active ? (store.dark ? pineDeep : onPine) : ink)),
                              Text('$count open', style: type(12, 500, active ? (store.dark ? pineDeep : onPine).withValues(alpha: .8) : muted)),
                            ]),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
                sectionTitle(
                  selected == 'All' ? 'All campus reports' : 'Reports at $selected',
                  action: selected == 'All' ? null : '+ Report here',
                  onAction: selected == 'All' ? null : () => open(context, ReportScreen(initialLocation: selected)),
                ),
                Segmented(const ['All', 'Lost', 'Found'], side, (v) => setState(() => side = v), colors: {'Lost': brick, 'Found': pine}),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  empty('no_results', selected == 'All' ? 'No reports yet' : 'Nothing reported at $selected', 'Try another campus zone or post a new report.'),
                for (final (n, i) in filtered.indexed) ItemCard(i, index: n, hero: 'loc'),
              ],
            );
          },
        ),
      );
}

// ---------------- LEADERBOARD ----------------

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static const _allBadges = [
    Award('First post', '📝', 'Post your first lost or found report'),
    Award('Good Samaritan', '🤝', 'Return 1 item to its owner'),
    Award('Campus Hero', '🦸', 'Return 3 items to their owners'),
    Award('Active', '🔥', 'Post 5 or more reports'),
    Award('Legend', '🏆', 'Reach 50 karma points'),
  ];

  Widget _podium((String, String, int) entry, int place, double height, Color medal) => Expanded(
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          avatar(entry.$2, place == 1 ? 58 : 48, color: medal),
          const SizedBox(height: 6),
          Text(entry.$2.split(' ').first, maxLines: 1, overflow: TextOverflow.ellipsis, style: type(13.5, 650)),
          Text('${entry.$3} pts', style: type(12, 700, medal)),
          const SizedBox(height: 8),
          Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              color: medal.withValues(alpha: store.dark ? .22 : .16),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              border: Border.all(color: medal.withValues(alpha: .4)),
            ),
            child: Center(child: Text('#$place', style: heading(22, medal))),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Campus leaderboard')),
        body: ListenableBuilder(
          listenable: store,
          builder: (_, __) {
            final board = store.leaderboard();
            final myBadges = store.badgesOf(store.email).map((b) => b.name).toSet();
            final myRank = board.indexWhere((e) => e.$1 == store.email) + 1;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                FadeIn(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(gradient: pineGradient, borderRadius: BorderRadius.circular(26), boxShadow: softShadow),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Container(color: sage, padding: const EdgeInsets.all(4), child: art('leaderboard', 82)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Campus Heroes', style: heading(22, onPine)),
                          const SizedBox(height: 4),
                          Text(
                            myRank > 0
                                ? 'You are #$myRank with ${store.karmaOf(store.email)} karma.'
                                : 'Return items and post reports to earn karma.',
                            style: type(14, 400, onPine.withValues(alpha: .82)),
                          ),
                          const SizedBox(height: 8),
                          pill('+2 post · +10 return', Colors.white.withValues(alpha: .16), onPine, icon: Icons.auto_awesome),
                        ]),
                      ),
                    ]),
                  ),
                ),
                if (board.length >= 3) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 210,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      _podium(board[1], 2, 74, muted),
                      const SizedBox(width: 10),
                      _podium(board[0], 1, 102, ochre),
                      const SizedBox(width: 10),
                      _podium(board[2], 3, 58, const Color(0xFFB5784A)),
                    ]),
                  ),
                ],
                sectionTitle('Rankings'),
                for (final (idx, entry) in board.indexed)
                  FadeIn(
                    index: idx,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Panel(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        color: entry.$1 == store.email ? sage.withValues(alpha: store.dark ? .7 : .65) : card,
                        child: Row(children: [
                          SizedBox(
                            width: 32,
                            child: Text('#${idx + 1}', style: heading(16, idx == 0 ? ochre : muted)),
                          ),
                          avatar(entry.$2, 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Flexible(child: Text(entry.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: type(15.5, 650))),
                                if (entry.$1 == store.email) ...[const SizedBox(width: 6), pill('You', pine, store.dark ? pineDeep : onPine)],
                              ]),
                              Text(
                                '${store.returnedBy(entry.$1)} returned · ${store.badgesOf(entry.$1).length} badge${store.badgesOf(entry.$1).length == 1 ? '' : 's'}',
                                style: type(12.5, 500, muted),
                              ),
                            ]),
                          ),
                          Text('${entry.$3}', style: heading(19, pine)),
                          const SizedBox(width: 4),
                          Text('pts', style: type(12, 600, muted)),
                        ]),
                      ),
                    ),
                  ),
                sectionTitle('All badges'),
                for (final (idx, b) in _allBadges.indexed)
                  FadeIn(
                    index: idx,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Panel(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          Opacity(
                            opacity: myBadges.contains(b.name) ? 1 : .4,
                            child: Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: ochre.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
                              child: Text(b.emoji, style: const TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(b.name, style: type(15, 650)),
                              Text(b.hint, style: type(13, 400, muted)),
                            ]),
                          ),
                          if (myBadges.contains(b.name))
                            pill('Earned', pine.withValues(alpha: .15), pine, icon: Icons.check_rounded)
                          else
                            pill('Locked', sage, muted, icon: Icons.lock_outline_rounded),
                        ]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}

// ---------------- HELP / HOW IT WORKS ----------------

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _steps = [
    (Icons.add_circle_outline_rounded, '1. Post a report', 'Tap the + button to report a lost or found item. Add a photo, campus zone, and details so people recognise it quickly.'),
    (Icons.auto_awesome_rounded, '2. Get smart matches', 'Findly automatically compares lost and found reports by category, location, date, and description — or search with a photo.'),
    (Icons.verified_user_outlined, '3. Verify ownership', 'Finders can set a secret verification question. Claimers answer it to prove the item is really theirs.'),
    (Icons.chat_bubble_outline_rounded, '4. Chat & hand over', 'Once claimed, use in-app chat to agree on a safe, public campus meeting point like the library or cafeteria.'),
    (Icons.emoji_events_outlined, '5. Confirm & earn karma', 'Mark the item as returned to close the loop. Helpers earn +10 karma and unlock campus hero badges.'),
  ];

  static const _faqs = [
    ('What makes a good verification question?', 'Ask about a hidden detail not shown in your photo or description — like the wallpaper on a phone, a sticker inside a wallet, or the number of keys on a ring.'),
    ('What happens after 30 days?', 'Unclaimed found items older than 30 days are flagged with a reminder to hand them over to the university admin / student affairs office.'),
    ('How do rewards work?', 'Owners can optionally list a reward for urgent lost items. Any reward handover is arranged directly between the students when meeting on campus.'),
    ('How do I report a suspicious post?', 'Open the report, tap the menu button (⋯) in the top right, and select "Report post". Campus admins will review it immediately.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('How it works')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            FadeIn(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: pineGradient, borderRadius: BorderRadius.circular(24), boxShadow: softShadow),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Reuniting campus, one item at a time', style: heading(22, onPine)),
                  const SizedBox(height: 6),
                  Text('Follow these simple steps to report, match, and safely return lost belongings.', style: type(14, 400, onPine.withValues(alpha: .82))),
                ]),
              ),
            ),
            sectionTitle('Step by step'),
            for (final (idx, (icon, title, body)) in _steps.indexed)
              FadeIn(
                index: idx,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Panel(
                    padding: const EdgeInsets.all(16),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: sage, borderRadius: BorderRadius.circular(14)),
                        child: Icon(icon, color: pine, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(title, style: heading(16)),
                          const SizedBox(height: 4),
                          Text(body, style: type(14, 400, muted)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            sectionTitle('Frequently asked questions'),
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: [
                for (final (q, a) in _faqs)
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: Text(q, style: type(15, 650)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    children: [Text(a, style: type(14, 400, muted))],
                  ),
              ]),
            ),
            const SizedBox(height: 16),
            Panel(
              color: sage.withValues(alpha: store.dark ? .5 : .65),
              child: Row(children: [
                Icon(Icons.shield_outlined, color: pine, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Safety tip', style: heading(15.5)),
                    const SizedBox(height: 2),
                    Text('Always meet in well-lit public areas on campus (library desk, cafeteria, or Block A lobby) for item handovers.', style: type(13.5, 400, muted)),
                  ]),
                ),
              ]),
            ),
          ],
        ),
      );
}

// ---------------- PHOTO SEARCH ----------------

/// Share of pixels in each of 64 colour groups.
Future<List<double>> colours(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: 24, targetHeight: 24);
  final image = (await codec.getNextFrame()).image;
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  codec.dispose();
  final groups = List<double>.filled(64, 0);
  for (var p = 0; p < data.lengthInBytes; p += 4) {
    final group = (data.getUint8(p) >> 6) * 16 + (data.getUint8(p + 1) >> 6) * 4 + (data.getUint8(p + 2) >> 6);
    groups[group] += 4 / data.lengthInBytes;
  }
  return groups;
}

class PhotoSearchScreen extends StatefulWidget {
  const PhotoSearchScreen({super.key});
  @override
  State<PhotoSearchScreen> createState() => _PhotoSearchState();
}

class _PhotoSearchState extends State<PhotoSearchScreen> {
  Uint8List? queryPhoto;
  List<(Item, int)>? results;
  bool busy = false;

  Future<void> search(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, maxWidth: 800);
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      queryPhoto = bytes;
      busy = true;
    });
    await attempt(context, () async {
      final target = await colours(bytes);
      final scored = <(double, Item)>[];
      for (final item in store.items.where((i) => i.photo != null)) {
        final other = await colours(item.photo!);
        var score = 0.0;
        for (var g = 0; g < 64; g++) {
          score += target[g] < other[g] ? target[g] : other[g];
        }
        if (score > .3) scored.add((score, item));
      }
      scored.sort((a, b) => b.$1.compareTo(a.$1));
      results = [for (final s in scored.take(10)) (s.$2, (s.$1 * 100).round().clamp(1, 100))];
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Search by photo')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            FadeIn(
              child: Panel(
                padding: const EdgeInsets.all(18),
                child: Column(children: [
                  if (queryPhoto != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.memory(queryPhoto!, height: 180, width: double.infinity, fit: BoxFit.cover),
                    )
                  else
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(color: ochre.withValues(alpha: .1), borderRadius: BorderRadius.circular(18)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.image_search_rounded, size: 46, color: ochre),
                        const SizedBox(height: 8),
                        Text('Upload a photo of the item', style: heading(16)),
                        Text('We\'ll compare colour histograms with reported photos', style: type(13, 400, muted)),
                      ]),
                    ),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: busy ? null : () => search(ImageSource.gallery),
                        icon: busy
                            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: onPine))
                            : const Icon(Icons.photo_library_outlined),
                        label: Text(busy ? 'Searching…' : 'Gallery'),
                      ),
                    ),
                    if (!kIsWeb) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: busy ? null : () => search(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Camera'),
                        ),
                      ),
                    ],
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Text('Results are matched by colour distribution, so inspect each item to confirm.', style: type(13.5, 400, muted)),
            const SizedBox(height: 18),
            if (results != null && results!.isEmpty)
              empty('no_results', 'No similar photos found', 'Only reports with uploaded photos can be matched visually.'),
            if (results != null && results!.isNotEmpty) ...[
              Text('${results!.length} visual match${results!.length == 1 ? '' : 'es'}', style: type(14, 600, muted)),
              const SizedBox(height: 10),
              for (final (n, (i, score)) in results!.indexed) ItemCard(i, index: n, match: score, hero: 'photo'),
            ],
          ],
        ),
      );
}
