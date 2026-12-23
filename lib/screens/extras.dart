import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'details.dart';

List<(String, Item)> alerts() {
  final waiting = store.items.where((i) => store.mine(i) && i.status == Status.available).toList();
  return [
    for (final i in store.items) ...[
      if (store.mine(i) && i.status == Status.claimed) ('Someone claimed your item', i),
      if (i.claimedBy == store.email && i.status == Status.returned) ('Your claim was approved', i),
      if (i.rejected == store.email && i.claimedBy != store.email) ('Your claim was not approved', i),
      if (!store.mine(i) && i.status == Status.available && waiting.any((m) => m.category == i.category && m.lost != i.lost)) ('Possible match for your report', i),
    ]
  ];
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Alerts')),
        body: ListenableBuilder(
          listenable: store,
          builder: (_, __) {
            final list = alerts();
            return ListView(padding: const EdgeInsets.all(20), children: [
              if (list.isEmpty) empty('no_reports', 'No alerts yet.'),
              for (final (text, item) in list) ...[Text(text, style: type(16, 600)), const SizedBox(height: 6), ItemCard(item)],
            ]);
          },
        ),
      );
}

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
  List<Item>? results;
  bool busy = false;

  Future<void> search() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (file == null || !mounted) return;
    setState(() => busy = true);
    await attempt(context, () async {
      final target = await colours(await file.readAsBytes());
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
      results = [for (final s in scored.take(10)) s.$2];
    });
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Search by photo')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          FilledButton(onPressed: busy ? null : search, child: Text(busy ? 'Searching' : 'Choose a photo')),
          const SizedBox(height: 10),
          Text('Results are matched by colour, so check each item yourself.', style: type(15)),
          const SizedBox(height: 16),
          if (results?.isEmpty ?? false) empty('no_results', 'No similar photos found.'),
          for (final i in results ?? <Item>[]) ItemCard(i),
        ]),
      );
}
