import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, this.editing, this.initialLost, this.initialLocation});
  final Item? editing;
  final bool? initialLost;
  final String? initialLocation;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(editing == null ? 'New report' : 'Edit report')),
        body: ReportForm(
          editing: editing,
          initialLost: initialLost,
          initialLocation: initialLocation,
          onDone: () => Navigator.pop(context, true),
        ),
      );
}

class ReportForm extends StatefulWidget {
  const ReportForm({super.key, required this.onDone, this.editing, this.initialLost, this.initialLocation});
  final Item? editing;
  final bool? initialLost;
  final String? initialLocation;
  final VoidCallback onDone;
  @override
  State<ReportForm> createState() => _ReportState();
}

class _ReportState extends State<ReportForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), place = TextEditingController(), details = TextEditingController();
  final reward = TextEditingController(), question = TextEditingController();
  String side = 'Lost', category = categories.first, location = locations.first;
  DateTime date = DateTime.now();
  Uint8List? photo;
  bool urgent = false, busy = false;

  @override
  void initState() {
    super.initState();
    final item = widget.editing;
    if (item == null) {
      if (widget.initialLost != null) side = widget.initialLost! ? 'Lost' : 'Found';
      if (widget.initialLocation != null && locations.contains(widget.initialLocation)) location = widget.initialLocation!;
      return;
    }
    name.text = item.name;
    place.text = item.place;
    details.text = item.details;
    side = item.lost ? 'Lost' : 'Found';
    category = item.category;
    location = item.location;
    date = item.date;
    photo = item.photo;
    urgent = item.urgent;
    reward.text = item.reward > 0 ? '${item.reward}' : '';
    question.text = item.question;
  }

  @override
  void dispose() {
    for (final c in [name, place, details, reward, question]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 800, maxHeight: 800, imageQuality: 60);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => photo = bytes);
    } catch (_) {
      if (mounted) toast(context, 'Could not open that photo. Try another.', icon: Icons.error_outline);
    }
  }

  Future<void> pickDate() async {
    final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2025), lastDate: DateTime.now());
    if (d != null && mounted) setState(() => date = d);
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return toast(context, 'Please fill in the highlighted fields', icon: Icons.info_outline);
    setState(() => busy = true);
    final lost = side == 'Lost';
    final item = Item(name.text.trim(), category, place.text.trim(), details.text.trim(), date,
        lost: lost, photo: photo, location: location,
        reward: lost ? int.tryParse(reward.text.trim()) ?? 0 : 0, urgent: lost && urgent, question: lost ? '' : question.text.trim());
    final old = widget.editing;
    final ok = await attempt(context, () => old == null ? store.add(item) : store.edit(old, item));
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) return;
    toast(context, old == null ? 'Report posted · +2 karma' : 'Changes saved');
    widget.onDone();
  }

  Widget label(String text, [String? hint]) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(children: [
          Text(text, style: type(14.5, 700)),
          if (hint != null) ...[const SizedBox(width: 6), Text(hint, style: type(13, 400, muted))],
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final lost = side == 'Lost';
    final accent = lost ? brick : pine;
    return Form(
      key: form,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 40), children: [
        Segmented(const ['Lost', 'Found'], side, (v) => setState(() => side = v), colors: {'Lost': brick, 'Found': pine}),
        const SizedBox(height: 16),
        // Photo area
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 200,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: store.dark ? .14 : .06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accent.withValues(alpha: .3), width: 1.5),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: photo != null
                ? Stack(fit: StackFit.expand, children: [
                    Image.memory(photo!, fit: BoxFit.cover),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Row(children: [
                        IconButton.filledTonal(onPressed: () => pickPhoto(ImageSource.gallery), icon: const Icon(Icons.edit_outlined)),
                        IconButton.filledTonal(onPressed: () => setState(() => photo = null), icon: const Icon(Icons.delete_outline)),
                      ]),
                    ),
                  ])
                : Row(children: [
                    Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: art(lost ? 'lost' : 'found', 170).withKey(side))),
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text('Add a photo', style: heading(17)),
                        Text('Helps people recognise it', style: type(12.5, 400, muted)),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(minimumSize: const Size(130, 44)),
                            onPressed: () => pickPhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined, size: 19), label: const Text('Gallery')),
                        const SizedBox(height: 6),
                        if (!kIsWeb)
                          TextButton.icon(onPressed: () => pickPhoto(ImageSource.camera), icon: const Icon(Icons.photo_camera_outlined, size: 19), label: const Text('Camera')),
                      ]),
                    ),
                  ]),
          ),
        ),
        label('What is it?'),
        field(name, 'Item name', icon: Icons.label_outline_rounded, hint: lost ? 'e.g. Black AirPods case' : 'e.g. Student ID card'),
        label('Category'),
        chips(categories, category, (v) => setState(() => category = v), icons: categoryIcons, customCategoryIcons: true),
        label(lost ? 'Where did you lose it?' : 'Where did you find it?'),
        chips(locations, location, (v) => setState(() => location = v)),
        const SizedBox(height: 14),
        field(place, 'Exact spot', icon: Icons.place_outlined, hint: 'e.g. 2nd floor, near the printers'),
        field(details, 'Description', lines: 3, icon: Icons.notes_rounded, hint: 'Colour, brand, marks, what\'s inside…'),
        Panel(
          onTap: pickDate,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Icon(Icons.event_outlined, color: pine),
            const SizedBox(width: 12),
            Expanded(child: Text(lost ? 'Date lost' : 'Date found', style: type(15, 600))),
            Text('${date.day}/${date.month}/${date.year}', style: type(15, 600, pine)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: muted),
          ]),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: lost
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  label('Reward', '(optional)'),
                  field(reward, 'Reward amount (Rs)', icon: Icons.card_giftcard_rounded, keyboard: TextInputType.number,
                      check: (v) => (v == null || v.trim().isEmpty || int.tryParse(v.trim()) != null) ? null : 'Numbers only'),
                  Panel(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: SwitchListTile(
                      value: urgent,
                      onChanged: (v) => setState(() => urgent = v),
                      title: Text('Mark as urgent', style: type(15, 650)),
                      subtitle: Text('Highlights your report in the feed', style: type(13, 400, muted)),
                      secondary: Icon(Icons.bolt_rounded, color: brick),
                    ),
                  ),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  label('Verification question', '(recommended)'),
                  field(question, 'Ask something only the owner knows', icon: Icons.verified_user_outlined,
                      hint: 'e.g. What sticker is on the back?', check: (_) => null),
                  Text('The claimer must answer this. Keep that detail out of the description.', style: type(13, 400, muted)),
                ]),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: accent),
          onPressed: busy ? null : submit,
          icon: busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: onPine)) : const Icon(Icons.send_rounded),
          label: Text(busy ? 'Saving…' : widget.editing == null ? 'Post ${lost ? 'lost' : 'found'} report' : 'Save changes'),
        ),
      ]),
    );
  }
}

extension on Widget {
  Widget withKey(Object k) => KeyedSubtree(key: ValueKey(k), child: this);
}
