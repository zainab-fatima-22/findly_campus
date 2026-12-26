import 'package:flutter/material.dart';
import 'data.dart';
import 'theme.dart';
import 'screens/details.dart';

Widget art(String name, [double height = 200]) => Image.asset('assets/images/$name.png', height: height, fit: BoxFit.contain);

Widget categoryGlyph(String category, {double size = 28, Color? color}) {
  final asset = categoryAssetIcons[category];
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 240),
    switchInCurve: Curves.easeOutCubic,
    child: store.customIcons && asset != null
        ? Image.asset('assets/icons/$asset.png', key: ValueKey('custom-$category-$size'), width: size, height: size, fit: BoxFit.contain)
        : Icon(categoryIcons[category] ?? Icons.inventory_2_outlined, key: ValueKey('mat-$category-$size'), size: size, color: color ?? pine),
  );
}

Widget actionGlyph(bool lost, {double size = 28, Color? color}) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      child: store.customIcons
          ? Image.asset('assets/icons/${lost ? 'action_lost' : 'action_found'}.png', key: ValueKey('act-c-$lost'), width: size, height: size, fit: BoxFit.contain)
          : Icon(lost ? Icons.sentiment_dissatisfied_outlined : Icons.volunteer_activism_outlined,
              key: ValueKey('act-m-$lost'), size: size * .85, color: color ?? (lost ? brick : pine)),
    );

Future<T?> open<T>(BuildContext context, Widget page) => Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));

void toast(BuildContext context, String text, {IconData icon = Icons.check_circle_rounded}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [Icon(icon, color: onPine, size: 20), const SizedBox(width: 10), Expanded(child: Text(text, style: type(15, 500, onPine)))]),
    ));
}

Future<bool> attempt(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    debugPrint('$e');
    if (context.mounted) toast(context, 'That did not work. Check your connection and try again.', icon: Icons.error_outline);
    return false;
  }
}

String? required(String? v) => (v == null || v.trim().isEmpty) ? 'Fill in this field' : null;

Widget field(TextEditingController c, String label,
        {int lines = 1, bool secret = false, IconData? icon, String? hint, TextInputType? keyboard, String? Function(String?)? check, Widget? suffix}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        maxLines: lines,
        obscureText: secret,
        keyboardType: keyboard,
        validator: check ?? required,
        style: type(16, 500),
        decoration: InputDecoration(
            labelText: label, hintText: hint, alignLabelWithHint: true, suffixIcon: suffix,
            prefixIcon: icon == null ? null : Icon(icon, size: 21)),
      ),
    );

Widget chips(List<String> options, String selected, ValueChanged<String> pick,
    {Map<String, IconData>? icons, bool customCategoryIcons = false, bool scroll = false}) {
  final list = [
    for (final o in options)
      ChoiceChip(
        avatar: customCategoryIcons && store.customIcons && categoryAssetIcons.containsKey(o)
            ? Image.asset('assets/icons/${categoryAssetIcons[o]}.png', width: 20, height: 20, fit: BoxFit.contain)
            : (icons?[o] == null ? null : Icon(icons![o], size: 17, color: o == selected ? (store.dark ? pineDeep : onPine) : muted)),
        label: Text(o),
        labelStyle: type(14, 600, o == selected ? (store.dark ? pineDeep : onPine) : ink),
        selected: o == selected,
        onSelected: (_) => pick(o),
      )
  ];
  if (!scroll) return Wrap(spacing: 8, runSpacing: 8, children: list);
  return SizedBox(
    height: 44,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => list[i],
    ),
  );
}

/// A segmented two/three-way toggle with a sliding pill.
class Segmented extends StatelessWidget {
  const Segmented(this.options, this.selected, this.onPick, {super.key, this.colors});
  final List<String> options;
  final String selected;
  final ValueChanged<String> onPick;
  final Map<String, Color>? colors;
  @override
  Widget build(BuildContext context) {
    final idx = options.indexOf(selected);
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: sage, borderRadius: BorderRadius.circular(18)),
      child: LayoutBuilder(builder: (_, box) {
        final w = box.maxWidth / options.length;
        return Stack(children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            left: w * idx,
            width: w,
            top: 0,
            bottom: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              decoration: BoxDecoration(color: colors?[selected] ?? card, borderRadius: BorderRadius.circular(14), boxShadow: softShadow),
            ),
          ),
          Row(children: [
            for (final o in options)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onPick(o),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: type(15, 650, o == selected ? (colors?[o] != null ? Colors.white : ink) : muted),
                      child: Text(o),
                    ),
                  ),
                ),
              ),
          ]),
        ]);
      }),
    );
  }
}

Widget empty(String image, String title, [String? sub]) => FadeIn(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(children: [
          art(image, 170),
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: heading(19)),
          if (sub != null) ...[const SizedBox(height: 6), Text(sub, textAlign: TextAlign.center, style: type(15, 400, muted))],
        ]),
      ),
    );

Widget thumb(Item i, double size, {double radius = 16}) {
  final tint = categoryTints[i.category] ?? pine;
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: i.photo != null
        ? Image.memory(i.photo!, width: size, height: size, fit: BoxFit.cover)
        : Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [tint.withValues(alpha: store.dark ? .35 : .18), tint.withValues(alpha: store.dark ? .18 : .08)]),
            ),
            child: Center(
              child: categoryGlyph(
                i.category,
                size: store.customIcons ? size * .62 : size * .42,
                color: store.dark ? tint.withValues(alpha: .95) : tint,
              ),
            ),
          ),
  );
}

Widget pill(String text, Color bg, Color fg, {IconData? icon}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
        Text(text, style: type(12.5, 700, fg)),
      ]),
    );

Widget tag(Item i) => pill(i.lost ? 'LOST' : 'FOUND', i.lost ? brick : pine, store.dark ? pineDeep : Colors.white);

Widget statusPill(Item i) => switch (i.status) {
      Status.available => pill('Open', sage, pine, icon: Icons.radio_button_checked),
      Status.claimed => pill('Claim pending', ochre.withValues(alpha: .18), ochre, icon: Icons.hourglass_top_rounded),
      Status.returned => pill('Returned', pine.withValues(alpha: .15), pine, icon: Icons.verified_rounded),
    };

Widget avatar(String name, double size, {Color? color}) {
  final initials = name.trim().isEmpty ? '?' : name.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join();
  final c = color ?? pine;
  return Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: .15), border: Border.all(color: c.withValues(alpha: .35), width: 1.5)),
    child: Text(initials, style: type(size * .36, 700, c, 'Bricolage')),
  );
}

/// Rounded surface card.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.color});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: color ?? card, borderRadius: BorderRadius.circular(22), boxShadow: softShadow,
            border: store.dark ? Border.all(color: line) : null),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(borderRadius: BorderRadius.circular(22), onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

Widget sectionTitle(String text, {String? action, VoidCallback? onAction}) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(children: [
        Expanded(child: Text(text, style: heading(19))),
        if (action != null) GestureDetector(onTap: onAction, child: Text(action, style: type(14, 650, pine))),
      ]),
    );

/// Fades + slides in its child; [index] staggers lists.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child, this.index = 0, this.offset = 24});
  final Widget child;
  final int index;
  final double offset;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 380 + (index.clamp(0, 6) * 55)),
        curve: Curves.easeOutQuart,
        builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * offset), child: c)),
        child: child,
      );
}

/// Scales down slightly when pressed.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapCancel: () => setState(() => down = false),
        onTapUp: (_) => setState(() => down = false),
        onTap: widget.onTap,
        child: AnimatedScale(scale: down ? .965 : 1, duration: const Duration(milliseconds: 140), curve: Curves.easeOutCubic, child: widget.child),
      );
}

class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key, this.index = 0, this.match, this.hero = 'item'});
  final Item item;
  final int index;
  final int? match;
  final String hero;
  @override
  Widget build(BuildContext context) {
    final saved = store.bookmarks.contains(item.id);
    return FadeIn(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Pressable(
          onTap: () => open(context, DetailsScreen(item, hero: '$hero-${item.id}')),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: card, borderRadius: BorderRadius.circular(22), boxShadow: softShadow,
                border: Border.all(color: item.urgent && item.status == Status.available ? brick.withValues(alpha: .45) : (store.dark ? line : Colors.transparent))),
            child: Row(children: [
              Hero(tag: '$hero-${item.id}', child: thumb(item, 92)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    tag(item),
                    const SizedBox(width: 6),
                    if (item.urgent && item.status == Status.available) pill('Urgent', brick.withValues(alpha: .12), brick, icon: Icons.bolt_rounded),
                    if (match != null) pill('$match% match', ochre.withValues(alpha: .16), ochre, icon: Icons.auto_awesome),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => store.toggleBookmark(item),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                        child: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, key: ValueKey(saved), color: saved ? pine : muted, size: 22),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: heading(17.5)),
                  const SizedBox(height: 3),
                  Row(children: [
                    Icon(Icons.place_outlined, size: 15, color: muted),
                    const SizedBox(width: 3),
                    Flexible(child: Text(item.location, maxLines: 1, overflow: TextOverflow.ellipsis, style: type(13.5, 500, muted))),
                    Text('  ·  ${ago(item.created)}', style: type(13.5, 400, muted)),
                  ]),
                  const SizedBox(height: 7),
                  Row(children: [
                    statusPill(item),
                    if (item.reward > 0) ...[const SizedBox(width: 6), pill('Rs ${item.reward}', ochre.withValues(alpha: .16), ochre, icon: Icons.card_giftcard_rounded)],
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Compact vertical card for horizontal carousels.
class MiniCard extends StatelessWidget {
  const MiniCard(this.item, {super.key});
  final Item item;
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => open(context, DetailsScreen(item, hero: 'mini-${item.id}')),
        child: Container(
          width: 160,
          margin: const EdgeInsets.only(right: 12, bottom: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(22), boxShadow: softShadow, border: store.dark ? Border.all(color: line) : null),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              Hero(tag: 'mini-${item.id}', child: thumb(item, 140)),
              Positioned(top: 8, left: 8, child: tag(item)),
            ]),
            const SizedBox(height: 10),
            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: heading(15.5)),
            const SizedBox(height: 2),
            Text('${item.location} · ${ago(item.created)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: type(12.5, 500, muted)),
          ]),
        ),
      );
}
