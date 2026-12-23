import 'package:flutter/material.dart';
import 'data.dart';
import 'theme.dart';
import 'screens/details.dart';

Widget art(String name, [double height = 200]) => Image.asset('assets/images/$name.png', height: height, fit: BoxFit.contain);

void open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text, style: type(16, 500, paper))));

String? required(String? v) => (v == null || v.trim().isEmpty) ? 'Fill in this field' : null;

Widget field(TextEditingController c, String label, {int lines = 1, bool secret = false, String? Function(String?)? check}) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(controller: c, maxLines: lines, obscureText: secret, validator: check ?? required, decoration: InputDecoration(labelText: label, alignLabelWithHint: true)),
    );

Widget chips(List<String> options, String selected, ValueChanged<String> pick) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [for (final o in options) ChoiceChip(label: Text(o, style: type(15, 500)), selected: o == selected, onSelected: (_) => pick(o))],
    );

Widget empty(String image, String text) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [art(image, 170), const SizedBox(height: 16), Text(text, textAlign: TextAlign.center, style: type(17, 500))]),
    );

Widget thumb(Item i, double size) => i.photo != null
    ? Image.memory(i.photo!, width: size, height: size, fit: BoxFit.cover)
    : Container(width: size, height: size, color: sage, child: Icon(const [Icons.badge_outlined, Icons.wallet, Icons.key, Icons.menu_book, Icons.water_drop_outlined, Icons.inventory_2_outlined][categories.indexOf(i.category)], color: pine, size: size * .4));

Widget tag(Item i) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: i.lost ? brick : pine, borderRadius: const BorderRadius.horizontal(left: Radius.circular(3), right: Radius.circular(14))),
      child: Text('${i.lost ? 'Lost' : 'Found'}, ${i.status.name}', style: type(14, 600, Colors.white)),
    );

class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key});
  final Item item;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => open(context, DetailsScreen(item)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: thumb(item, 84)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.name, style: heading(19)),
                    Text('${item.place}, ${item.day}', style: type(15)),
                    const SizedBox(height: 6),
                    tag(item),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}
