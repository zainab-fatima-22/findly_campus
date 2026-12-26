import 'package:flutter/material.dart';
import 'data.dart';

// Brand palette (pine / paper / sage / brick) — adapts to dark mode.
bool get _d => store.dark;
Color get pine => _d ? const Color(0xFF7CC29E) : const Color(0xFF1F4D3A);
Color get pineDeep => const Color(0xFF173B2C);
Color get paper => _d ? const Color(0xFF0F1512) : const Color(0xFFF7F5EF);
Color get card => _d ? const Color(0xFF18211C) : Colors.white;
Color get ink => _d ? const Color(0xFFE6ECE8) : const Color(0xFF17201B);
Color get muted => _d ? const Color(0xFF9AA8A0) : const Color(0xFF5E6B64);
Color get sage => _d ? const Color(0xFF243229) : const Color(0xFFDCE6DD);
Color get line => _d ? const Color(0xFF2A3730) : const Color(0xFFE7E4DA);
Color get brick => _d ? const Color(0xFFE07A6E) : const Color(0xFFA63D32);
const ochre = Color(0xFFC8963E);
const onPine = Color(0xFFF7F5EF);

LinearGradient get pineGradient => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2A6A50), Color(0xFF1F4D3A), Color(0xFF15362A)],
    );

List<BoxShadow> get softShadow => _d
    ? const []
    : [BoxShadow(color: const Color(0xFF1F4D3A).withValues(alpha: .07), blurRadius: 24, offset: const Offset(0, 8))];

const categoryIcons = <String, IconData>{
  'ID card': Icons.badge_outlined,
  'Wallet': Icons.account_balance_wallet_outlined,
  'Keys': Icons.key_outlined,
  'Phone': Icons.smartphone_outlined,
  'Electronics': Icons.headphones_outlined,
  'Bag': Icons.backpack_outlined,
  'Books': Icons.menu_book_outlined,
  'Bottle': Icons.water_drop_outlined,
  'Clothing': Icons.checkroom_outlined,
  'Other': Icons.inventory_2_outlined,
};

const categoryAssetIcons = <String, String>{
  'ID card': 'id_card',
  'Wallet': 'wallet',
  'Keys': 'keys',
  'Phone': 'phone',
  'Electronics': 'electronics',
  'Bag': 'bag',
  'Books': 'books',
  'Bottle': 'bottle',
  'Clothing': 'clothing',
  'Other': 'other',
};

const categoryTints = <String, Color>{
  'ID card': Color(0xFF3F7A63),
  'Wallet': Color(0xFF8A5A3B),
  'Keys': Color(0xFFC8963E),
  'Phone': Color(0xFF4A6378),
  'Electronics': Color(0xFF6B5B7B),
  'Bag': Color(0xFF7A6A3F),
  'Books': Color(0xFFA63D32),
  'Bottle': Color(0xFF3C7A85),
  'Clothing': Color(0xFF8A4F6B),
  'Other': Color(0xFF5E6B64),
};

TextStyle type(double size, [double weight = 400, Color? color, String family = 'Figtree']) => TextStyle(
    fontFamily: family, fontSize: size, color: color ?? ink, height: 1.35, fontVariations: [FontVariation('wght', weight)]);
TextStyle heading(double size, [Color? color]) => type(size, 700, color ?? ink, 'Bricolage');

ThemeData appTheme() {
  OutlineInputBorder border(Color c, [double w = 1.2]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
  final scheme = (_d ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
      primary: pine, onPrimary: _d ? pineDeep : onPine, secondary: pine, secondaryContainer: sage,
      surface: paper, onSurface: ink, error: brick, surfaceContainerHighest: sage);
  return ThemeData(
    useMaterial3: true,
    brightness: _d ? Brightness.dark : Brightness.light,
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: paper,
    colorScheme: scheme,
    splashFactory: InkSparkle.splashFactory,
    textTheme: TextTheme(bodyLarge: type(16), bodyMedium: type(15), titleMedium: type(17, 600)),
    appBarTheme: AppBarTheme(
        backgroundColor: paper, surfaceTintColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        centerTitle: false, foregroundColor: ink, titleTextStyle: heading(22)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: card, contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        labelStyle: type(15, 500, muted), hintStyle: type(15, 400, muted), prefixIconColor: muted,
        enabledBorder: border(line), focusedBorder: border(pine, 1.8), errorBorder: border(brick), focusedErrorBorder: border(brick, 1.8)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56), backgroundColor: pine, foregroundColor: _d ? pineDeep : onPine,
            textStyle: type(16.5, 650), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)))),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52), foregroundColor: ink, side: BorderSide(color: line, width: 1.4),
            textStyle: type(15.5, 600), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: pine, textStyle: type(15.5, 600))),
    chipTheme: ChipThemeData(
        backgroundColor: card, selectedColor: pine, side: BorderSide(color: line), showCheckmark: false,
        labelStyle: type(14, 600), secondaryLabelStyle: type(14, 600, _d ? pineDeep : onPine),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), shape: const StadiumBorder()),
    snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating, backgroundColor: _d ? sage : pineDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
    bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: paper, surfaceTintColor: Colors.transparent, showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28)))),
    dialogTheme: DialogThemeData(backgroundColor: paper, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
    dividerTheme: DividerThemeData(color: line, thickness: 1),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
    }),
  );
}
