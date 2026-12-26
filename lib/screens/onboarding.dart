import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends State<OnboardingScreen> {
  final pager = PageController();
  int page = 0;

  static const slides = [
    ('onboard_1', 'Lost something\non campus?', 'Your ID card, keys or AirPods — post it in seconds and let the whole campus help you look.'),
    ('onboard_2', 'Smart matches,\nreal-time alerts', 'We match lost and found reports by category, place and description, and ping you when something fits.'),
    ('onboard_3', 'Return it.\nEarn karma.', 'Verify owners with a secret question, chat safely, and climb the campus leaderboard for every good deed.'),
    ('welcome', 'Welcome to\nFindly Campus', 'Join your university community and make sure nothing stays lost for long.'),
  ];

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  bool get last => page == slides.length - 1;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(gradient: pineGradient, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.travel_explore_rounded, color: onPine, size: 20),
                ),
                const SizedBox(width: 10),
                Text('Findly', style: heading(22)),
                const Spacer(),
                AnimatedOpacity(
                  opacity: last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                      onPressed: () => pager.animateToPage(slides.length - 1, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic),
                      child: Text('Skip', style: type(15, 600, muted))),
                ),
              ]),
            ),
            Expanded(
              child: PageView.builder(
                controller: pager,
                itemCount: slides.length,
                onPageChanged: (v) => setState(() => page = v),
                itemBuilder: (_, i) {
                  final (img, title, sub) = slides[i];
                  return AnimatedBuilder(
                    animation: pager,
                    builder: (_, child) {
                      final p = pager.hasClients && pager.position.haveDimensions ? (pager.page ?? 0) - i : 0.0;
                      return Opacity(
                        opacity: (1 - p.abs()).clamp(0, 1),
                        child: Transform.translate(offset: Offset(p * -60, 0), child: child),
                      );
                    },
                    child: LayoutBuilder(
                      builder: (_, box) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(color: sage.withValues(alpha: .55), shape: BoxShape.circle),
                                child: ClipOval(child: art(img, (box.maxHeight * .42).clamp(180, 320))),
                              ),
                            ),
                            const SizedBox(height: 36),
                            Text(title, style: heading(34).copyWith(height: 1.1)),
                            const SizedBox(height: 14),
                            Text(sub, style: type(16.5, 400, muted)),
                          ]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
              child: Column(children: [
                Row(children: [
                  for (var i = 0; i < slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.only(right: 6),
                      width: i == page ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(color: i == page ? pine : line, borderRadius: BorderRadius.circular(8)),
                    ),
                  const Spacer(),
                  if (!last)
                    GestureDetector(
                      onTap: () => pager.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(gradient: pineGradient, shape: BoxShape.circle, boxShadow: softShadow),
                        child: const Icon(Icons.arrow_forward_rounded, color: onPine),
                      ),
                    ),
                ]),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: last
                      ? Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Column(children: [
                            FilledButton(onPressed: () => open(context, const AuthScreen(register: true)), child: const Text('Create an account')),
                            const SizedBox(height: 10),
                            OutlinedButton(onPressed: () => open(context, const AuthScreen()), child: const Text('I already have an account')),
                          ]),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ]),
            ),
          ]),
        ),
      );
}
