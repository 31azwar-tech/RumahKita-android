import 'package:flutter/material.dart';
import 'tokens.dart';

/// Menyediakan RkPalette ke seluruh widget tree lewat InheritedWidget,
/// sehingga akses warna sederhana: `context.rk`.
class RkTheme extends InheritedWidget {
  final RkPalette palette;
  const RkTheme({super.key, required this.palette, required super.child});

  static RkPalette of(BuildContext context) {
    final w = context.dependOnInheritedWidgetOfExactType<RkTheme>();
    assert(w != null, 'RkTheme tidak ditemukan di atas widget ini');
    return w!.palette;
  }

  @override
  bool updateShouldNotify(RkTheme oldWidget) => palette != oldWidget.palette;
}

extension RkContext on BuildContext {
  RkPalette get rk => RkTheme.of(this);
}

const _fontFamily = 'PlusJakartaSans';

ThemeData buildTheme(Brightness brightness) {
  final pal =
      brightness == Brightness.dark ? RkPalette.dark : RkPalette.light;
  final base = brightness == Brightness.dark
      ? ThemeData.dark(useMaterial3: true)
      : ThemeData.light(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: pal.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: RkColors.gold,
      secondary: RkColors.teal,
      surface: pal.card,
      error: RkColors.expense,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: _fontFamily,
      bodyColor: pal.ink,
      displayColor: pal.ink,
    ),
    fontFamily: _fontFamily,
    splashFactory: InkRipple.splashFactory,
    dividerColor: pal.line,
    canvasColor: pal.card,
    appBarTheme: AppBarTheme(
      backgroundColor: pal.bg,
      foregroundColor: pal.ink,
      elevation: 0,
      centerTitle: false,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: pal.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}
