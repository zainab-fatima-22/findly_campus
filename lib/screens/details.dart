import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'report.dart';

Future<bool> attempt(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (_) {
    if (context.mounted) toast(context, 'That did not work. Check your connection and try again.');
    return false;
  }
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.initial, {super.key});
  final Item initial;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Item details')),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final item = store.items.where((i) => i.id == initial.id).firstOrNull;
            if (item == null) return Center(child: empty('empty', 'This report was removed.'));
            final owner = store.mine(item);
            final claimed = item.status == Status.claimed;
            return ListView(padding: const EdgeInsets.all(20), children: [
              Center(child: ClipRRect(borderRadius: BorderRadius.circular(16), child: thumb(item, 240))),
              const SizedBox(height: 20),
              Text(item.name, style: heading(28)),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: tag(item)),
              const SizedBox(height: 16),
              Text('${item.category}\n${item.place}\n${item.day}', style: type(17, 600)),
              const SizedBox(height: 12),
              Text(item.details, style: type(16)),
              const SizedBox(height: 24),
              if (item.claimedBy.isNotEmpty && (owner || store.admin || item.claimedBy == store.email))
                FutureBuilder(
                  future: store.proof(item),
                  builder: (_, s) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Text('Claim by ${item.claimedBy}\n${s.data ?? ''}', style: type(16))),
                ),
              if (item.status == Status.returned) art('returned', 180),
              if ((owner || store.admin) && claimed) ...[
                FilledButton(onPressed: () => attempt(context, () => store.approve(item)), child: const Text('Approve and mark returned')),
                TextButton(onPressed: () => attempt(context, () => store.reject(item)), child: const Text('Reject claim')),
              ],
              if (owner && item.status == Status.available)
                FilledButton(onPressed: () => attempt(context, () => store.approve(item)), child: const Text('Mark as returned')),
              if (owner && item.status == Status.available)
                TextButton(
                  onPressed: () => open(context, Scaffold(
                    appBar: AppBar(title: const Text('Edit report')),
                    body: Builder(builder: (page) => ReportForm(editing: item, onDone: () => Navigator.pop(page))),
                  )),
                  child: Text('Edit report', style: type(16, 600, pine)),
                ),
              if (!owner && !item.lost && item.status == Status.available)
                FilledButton(onPressed: () => open(context, ClaimScreen(item)), child: const Text('Claim this item')),
              if (owner || store.admin)
                TextButton(
                  onPressed: () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(title: const Text('Delete this report?'), actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep')),
                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                      ]),
                    );
                    if (yes != true || !context.mounted) return;
                    final page = Navigator.of(context);
                    if (await attempt(context, () => store.remove(item))) page.pop();
                  },
                  child: Text('Delete report', style: type(16, 600, brick)),
                ),
            ]);
          },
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
      toast(context, 'Claim request sent');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Claim request')),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            art('claim'),
            const SizedBox(height: 20),
            Text('How do you know it is yours?', style: heading(24)),
            const SizedBox(height: 14),
            field(proof, 'A mark, contents or other proof', lines: 4),
            FilledButton(onPressed: busy ? null : send, child: Text(busy ? 'Sending' : 'Send claim request')),
          ]),
        ),
      );
}
