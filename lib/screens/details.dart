import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'report.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.initial, {super.key, this.hero});
  final Item initial;
  final String? hero;

  Widget info(Widget iconWidget, String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(18), border: Border.all(color: line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            iconWidget,
            const SizedBox(height: 8),
            Text(label, style: type(12, 600, muted)),
            Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: type(14.5, 650)),
          ]),
        ),
      );

  Widget step(String title, DateTime? at, bool done, {bool last = false}) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 22,
            height: 22,
            decoration: BoxDecoration(shape: BoxShape.circle, color: done ? pine : card, border: Border.all(color: done ? pine : line, width: 2)),
            child: done ? Icon(Icons.check_rounded, size: 14, color: store.dark ? pineDeep : onPine) : null,
          ),
          if (!last) Container(width: 2, height: 30, color: done ? pine.withValues(alpha: .5) : line),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Row(children: [
              Expanded(child: Text(title, style: type(15, done ? 650 : 500, done ? ink : muted))),
              if (at != null) Text(ago(at), style: type(13, 500, muted)),
            ]),
          ),
        ),
      ]);

  Future<void> share(BuildContext context, Item i) async {
    await Clipboard.setData(ClipboardData(
        text: '${i.lost ? '🔴 LOST' : '🟢 FOUND'}: ${i.name}\n📍 ${i.location} — ${i.place}\n📅 ${i.day}\n'
            '${i.reward > 0 ? '🎁 Reward: Rs ${i.reward}\n' : ''}${i.details}\n\nSeen it? Open Findly Campus to help.'));
    if (context.mounted) toast(context, 'Copied to clipboard — paste it in your class group!', icon: Icons.copy_rounded);
  }

  Future<void> confirmDelete(BuildContext context, Item item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: brick, size: 32),
        title: Text('Delete this report?', style: heading(20)),
        content: Text('This cannot be undone.', style: type(15, 400, muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: brick, minimumSize: const Size(100, 44)), onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final page = Navigator.of(context);
    if (await attempt(context, () => store.remove(item))) page.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final item = store.items.where((i) => i.id == initial.id).firstOrNull;
            if (item == null) return Scaffold(appBar: AppBar(), body: Center(child: empty('empty', 'This report was removed.')));
            final owner = store.mine(item);
            final claimed = item.status == Status.claimed;
            final saved = store.bookmarks.contains(item.id);
            final canSeeProof = item.claimedBy.isNotEmpty && (owner || store.admin || item.claimedBy == store.email);
            final matches = store.matchesFor(item).take(3).toList();
            return CustomScrollView(slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                stretch: true,
                backgroundColor: paper,
                leading: Padding(padding: const EdgeInsets.all(6), child: _circle(Icons.arrow_back_rounded, () => Navigator.pop(context))),
                actions: [
                  _circle(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, () => store.toggleBookmark(item), color: saved ? pine : null),
                  const SizedBox(width: 6),
                  _circle(Icons.ios_share_rounded, () => share(context, item)),
                  const SizedBox(width: 6),
                  if (!owner)
                    PopupMenuButton<String>(
                      icon: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: card, shape: BoxShape.circle), child: Icon(Icons.more_horiz_rounded, color: ink, size: 20)),
                      onSelected: (_) async {
                        if (await attempt(context, () => store.flag(item)) && context.mounted) toast(context, 'Thanks — an admin will review this post', icon: Icons.flag_outlined);
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                            value: 'flag',
                            child: Row(children: [Icon(Icons.flag_outlined, color: brick), const SizedBox(width: 10), Text(item.flags.contains(store.email) ? 'Reported' : 'Report post')])),
                      ],
                    ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(fit: StackFit.expand, children: [
                    GestureDetector(
                      onTap: item.photo == null
                          ? null
                          : () => showDialog<void>(
                                context: context,
                                builder: (c) => Dialog.fullscreen(
                                  backgroundColor: Colors.black,
                                  child: Stack(children: [
                                    Center(child: InteractiveViewer(child: Image.memory(item.photo!, fit: BoxFit.contain))),
                                    Positioned(
                                      top: 16,
                                      right: 16,
                                      child: SafeArea(
                                        child: IconButton.filledTonal(
                                          onPressed: () => Navigator.pop(c),
                                          icon: const Icon(Icons.close_rounded),
                                        ),
                                      ),
                                    ),
                                  ]),
                                ),
                              ),
                      child: Hero(
                        tag: hero ?? 'item-${item.id}',
                        child: item.photo != null
                            ? Image.memory(item.photo!, fit: BoxFit.cover)
                            : Container(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
                                  (categoryTints[item.category] ?? pine).withValues(alpha: .28),
                                  (categoryTints[item.category] ?? pine).withValues(alpha: .08),
                                ])),
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 24, bottom: 28),
                                  child: Center(
                                    child: categoryGlyph(
                                      item.category,
                                      size: store.customIcons ? 136 : 110,
                                      color: categoryTints[item.category],
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: paper,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  color: paper,
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 40),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      tag(item),
                      statusPill(item),
                      if (item.urgent && item.status == Status.available) pill('Urgent', brick.withValues(alpha: .12), brick, icon: Icons.bolt_rounded),
                    ]),
                    const SizedBox(height: 12),
                    Text(item.name, style: heading(28)),
                    const SizedBox(height: 12),
                    Row(children: [
                      avatar(item.who, 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(owner ? 'You' : item.who, style: type(14.5, 650)),
                          Text('Posted ${ago(item.created)} · ${store.karmaOf(item.owner)} karma', style: type(12.5, 400, muted)),
                        ]),
                      ),
                    ]),
                    if (item.reward > 0) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [ochre.withValues(alpha: .22), ochre.withValues(alpha: .08)]), borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          const Text('🎁', style: TextStyle(fontSize: 26)),
                          const SizedBox(width: 12),
                          Expanded(child: Text('Rs ${item.reward} reward offered for returning this', style: type(15, 650))),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 18),
                    IntrinsicHeight(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        info(categoryGlyph(item.category, size: store.customIcons ? 24 : 20, color: pine), 'Category', item.category),
                        const SizedBox(width: 10),
                        info(Icon(Icons.place_outlined, size: 20, color: pine), 'Location', item.location),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        info(Icon(Icons.my_location_rounded, size: 20, color: pine), 'Exact spot', item.place),
                        const SizedBox(width: 10),
                        info(Icon(Icons.event_outlined, size: 20, color: pine), item.lost ? 'Date lost' : 'Date found', item.day),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    Text('Description', style: heading(17)),
                    const SizedBox(height: 6),
                    Text(item.details, style: type(15.5, 400, muted)),
                    if (item.old && item.status == Status.available) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: sage, borderRadius: BorderRadius.circular(14)),
                        child: Row(children: [
                          Icon(Icons.info_outline_rounded, color: pine, size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Older than 30 days — it may have been handed to the admin office.', style: type(13.5, 500))),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Text('Timeline', style: heading(17)),
                    const SizedBox(height: 12),
                    step('Reported ${item.lost ? 'lost' : 'found'}', item.created, true),
                    step(item.lost ? 'Someone found it' : 'Owner claimed it', item.claimedAt, item.status != Status.available),
                    step('Returned to owner', item.returnedAt, item.status == Status.returned, last: true),
                    if (canSeeProof) ...[
                      const SizedBox(height: 18),
                      FutureBuilder(
                        future: store.proof(item),
                        builder: (_, s) => Panel(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Icon(Icons.verified_user_outlined, color: ochre),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item.lost ? 'Finder\'s message' : 'Claim proof', style: heading(16))),
                            ]),
                            const SizedBox(height: 4),
                            Text('From ${store.nameOf(item.claimedBy)} (${item.claimedBy})', style: type(13, 500, muted)),
                            if (item.question.isNotEmpty) ...[const SizedBox(height: 10), Text('Q: ${item.question}', style: type(14, 600, muted))],
                            const SizedBox(height: 6),
                            Text(s.data ?? '…', style: type(15, 500)),
                          ]),
                        ),
                      ),
                    ],
                    if (store.canChat(item)) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => open(context, ChatScreen(item)),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: Text('Message ${owner ? 'claimer' : (item.claimedBy == store.email ? item.who : 'both')} · ${store.chats[item.id]?.length ?? 0}'),
                      ),
                    ],
                    if (item.status == Status.returned) ...[const SizedBox(height: 16), art('returned', 170), Center(child: Text('Reunited! 🎉', style: heading(18, pine)))],
                    const SizedBox(height: 22),
                    if ((owner || store.admin) && claimed) ...[
                      FilledButton.icon(onPressed: () async {
                        if (await attempt(context, () => store.approve(item)) && context.mounted) toast(context, 'Marked as returned · +10 karma to the helper');
                      }, icon: const Icon(Icons.verified_rounded), label: const Text('Approve & mark returned')),
                      const SizedBox(height: 8),
                      OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: brick), onPressed: () => attempt(context, () => store.reject(item)), child: const Text('Reject claim')),
                    ],
                    if (owner && item.status == Status.available) ...[
                      FilledButton.icon(onPressed: () => attempt(context, () => store.approve(item)), icon: const Icon(Icons.task_alt_rounded), label: const Text('Mark as returned')),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(onPressed: () => open(context, ReportScreen(editing: item)), icon: const Icon(Icons.edit_outlined), label: const Text('Edit report')),
                    ],
                    if (!owner && item.rejected == store.email && item.status == Status.available) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: brick.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          Icon(Icons.info_outline_rounded, color: brick, size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Your previous claim was not approved. You can submit a new claim with clearer proof.', style: type(13.5, 500, brick))),
                        ]),
                      ),
                    ],
                    if (!owner && item.status == Status.available)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: item.lost ? pine : brick),
                        onPressed: () => open(context, ClaimScreen(item)),
                        icon: Icon(item.lost ? Icons.volunteer_activism_outlined : Icons.back_hand_outlined),
                        label: Text(item.lost ? 'I found this!' : 'This is mine — claim it'),
                      ),
                    if (owner || store.admin)
                      TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: brick),
                          onPressed: () => confirmDelete(context, item),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete report')),
                    if (matches.isNotEmpty && item.status == Status.available) ...[
                      sectionTitle('✨ Possible matches'),
                      for (final (n, (m, s)) in matches.indexed) ItemCard(m, index: n, match: s, hero: 'dmatch-${item.id}'),
                    ],
                  ]),
                ),
              ),
            ]);
          },
        ),
      );

  Widget _circle(IconData icon, VoidCallback onTap, {Color? color}) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: card, shape: BoxShape.circle, boxShadow: softShadow),
          child: Icon(icon, color: color ?? ink, size: 20),
        ),
      );
}

class ClaimScreen extends StatefulWidget {
  const ClaimScreen(this.item, {super.key});
  final Item item;
  @override
  State<ClaimScreen> createState() => _ClaimState();
}

class _ClaimState extends State<ClaimScreen> {
  final form = GlobalKey<FormState>();
  final proof = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    proof.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final ok = await attempt(context, () => store.claim(widget.item, proof.text.trim()));
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      toast(context, widget.item.lost ? 'Owner notified — they\'ll get in touch' : 'Claim request sent');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    return Scaffold(
      appBar: AppBar(title: Text(i.lost ? 'I found this' : 'Claim request')),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          FadeIn(child: art(i.lost ? 'found' : 'claim', 200)),
          const SizedBox(height: 20),
          Panel(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              thumb(i, 56, radius: 14),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(i.name, style: heading(16)),
                Text('${i.location} · ${i.day}', style: type(13, 500, muted)),
              ])),
            ]),
          ),
          const SizedBox(height: 22),
          if (i.question.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: ochre.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.verified_user_outlined, color: ochre),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Finder\'s verification question', style: type(13, 700, ochre)),
                  const SizedBox(height: 4),
                  Text(i.question, style: type(16, 650)),
                ])),
              ]),
            ),
            const SizedBox(height: 16),
          ] else
            Text(i.lost ? 'Where is it now?' : 'How do you know it\'s yours?', style: heading(22)),
          const SizedBox(height: 12),
          field(proof, i.question.isNotEmpty ? 'Your answer' : (i.lost ? 'Where and when you found it, how to collect' : 'A mark, contents or other proof'),
              lines: 4, icon: Icons.edit_note_rounded),
          Text('Your email will be shared with ${i.who} so you can arrange the handover.', style: type(13, 400, muted)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: busy ? null : send,
            icon: const Icon(Icons.send_rounded),
            label: Text(busy ? 'Sending…' : (i.lost ? 'Notify owner' : 'Send claim request')),
          ),
        ]),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen(this.item, {super.key});
  final Item item;
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final text = TextEditingController();
  final scroll = ScrollController();

  static const quick = ['Where can we meet?', 'I\'m at the library now', 'Can you share a photo?', 'Thank you so much! 🙏'];

  @override
  void initState() {
    super.initState();
    store.watchChat(widget.item);
  }

  @override
  void dispose() {
    text.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> send([String? preset]) async {
    final t = (preset ?? text.text).trim();
    if (t.isEmpty) return;
    text.clear();
    await attempt(context, () => store.send(widget.item, t));
    await Future.delayed(const Duration(milliseconds: 80));
    if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    final other = store.mine(i) ? store.nameOf(i.claimedBy) : i.who;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          avatar(other, 38),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(other, style: heading(16.5)),
            Text('About: ${i.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: type(12.5, 500, muted)),
          ])),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: ListenableBuilder(
            listenable: store,
            builder: (_, __) {
              final msgs = store.chats[i.id] ?? [];
              if (msgs.isEmpty) return ListView(children: [empty('chat_empty', 'Start the conversation', 'Agree on a safe, public place on campus to hand it over.')]);
              return ListView.builder(
                controller: scroll,
                padding: const EdgeInsets.all(16),
                itemCount: msgs.length,
                itemBuilder: (_, n) {
                  final m = msgs[n];
                  final me = m.from == store.email;
                  return FadeIn(
                    offset: 10,
                    child: Align(
                      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 300),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: me ? pineGradient : null,
                          color: me ? null : card,
                          border: me ? null : Border.all(color: line),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(me ? 18 : 4), bottomRight: Radius.circular(me ? 4 : 18)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(m.text, style: type(15, 500, me ? onPine : ink)),
                          const SizedBox(height: 2),
                          Text(ago(m.at), style: type(11, 500, me ? onPine.withValues(alpha: .7) : muted)),
                        ]),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [for (final q in quick) Padding(padding: const EdgeInsets.only(right: 8), child: ActionChip(label: Text(q, style: type(13, 600)), onPressed: () => send(q)))],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: text,
                  onSubmitted: (_) => send(),
                  textInputAction: TextInputAction.send,
                  decoration: const InputDecoration(hintText: 'Type a message…'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(minimumSize: const Size(54, 54)),
                onPressed: send,
                icon: const Icon(Icons.send_rounded),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
