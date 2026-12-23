import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'details.dart';

class ReportForm extends StatefulWidget {
  const ReportForm({super.key, required this.onDone, this.editing});
  final Item? editing;
  final VoidCallback onDone;
  @override
  State<ReportForm> createState() => _ReportState();
}

class _ReportState extends State<ReportForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), place = TextEditingController(), details = TextEditingController();
  String side = 'Lost', category = categories.first;
  DateTime date = DateTime.now();
  Uint8List? photo;

  @override
  void initState() {
    super.initState();
    final item = widget.editing;
    if (item == null) return;
    name.text = item.name;
    place.text = item.place;
    details.text = item.details;
    side = item.lost ? 'Lost' : 'Found';
    category = item.category;
    date = item.date;
    photo = item.photo;
  }

  @override
  void dispose() {
    for (final c in [name, place, details]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800, imageQuality: 60);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => photo = bytes);
    } catch (_) {
      if (mounted) toast(context, 'Could not open that photo. Try another.');
    }
  }

  Future<void> pickDate() async {
    final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2025), lastDate: DateTime.now());
    if (d != null && mounted) setState(() => date = d);
  }

  bool busy = false;

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final item = Item(name.text.trim(), category, place.text.trim(), details.text.trim(), date, lost: side == 'Lost', photo: photo);
    final old = widget.editing;
    final ok = await attempt(context, () => old == null ? store.add(item) : store.edit(old, item));
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) return;
    toast(context, old == null ? 'Report posted' : 'Changes saved');
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => Form(
        key: form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            art(side == 'Lost' ? 'lost' : 'found', 160),
            const SizedBox(height: 16),
            chips(const ['Lost', 'Found'], side, (v) => setState(() => side = v)),
            const SizedBox(height: 14),
            field(name, 'Item name'),
            chips(categories, category, (v) => setState(() => category = v)),
            const SizedBox(height: 14),
            field(place, 'Last known location'),
            field(details, 'Description', lines: 3),
            OutlinedButton.icon(onPressed: pickDate, icon: const Icon(Icons.event), label: Text('Date: ${date.day}/${date.month}/${date.year}')),
            OutlinedButton.icon(onPressed: pickPhoto, icon: const Icon(Icons.photo), label: Text(photo == null ? 'Add photo' : 'Change photo')),
            if (photo != null) Padding(padding: const EdgeInsets.only(top: 8), child: Image.memory(photo!, height: 160)),
            const SizedBox(height: 16),
            FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'Saving' : widget.editing == null ? 'Post report' : 'Save changes')),
            const SizedBox(height: 8),
            Text('Keep one detail private so you can check claims.', textAlign: TextAlign.center, style: type(14)),
          ]),
        ),
      );
}
