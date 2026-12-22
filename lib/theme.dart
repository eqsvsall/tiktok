import 'package:flutter/material.dart';

/// A full colour set for one mode (light or dark). Plain data -- no widget logic here.
class AppPalette {
  final Color bg, glass, paper, ink, dim, lilac, mint, peach, yellow, pink, danger, track, blue;
  const AppPalette({
    required this.bg, required this.glass, required this.paper, required this.ink, required this.dim,
    required this.lilac, required this.mint, required this.peach, required this.yellow, required this.pink,
    required this.danger, required this.track, required this.blue,
  });
}

const _light = AppPalette(
  bg: Color(0xFFF4F2EC),
  glass: Color(0x8CFFFFFF), // frosted white glass over the light bg
  paper: Color(0xFFFFFFFF),
  ink: Color(0xFF1A1A1E),
  dim: Color(0xFF6B6B73),
  lilac: Color(0xFFB9AEFF),
  mint: Color(0xFF8FE3C2),
  peach: Color(0xFFFFC9A6),
  yellow: Color(0xFFFFD866),
  pink: Color(0xFFFF8FB8),
  danger: Color(0xFFE5484D),
  track: Color(0x14000000),
  blue: Color(0xFF0A84FF),
);

const _dark = AppPalette(
  bg: Color(0xFF0A0A0F),
  glass: Color(0x1AFFFFFF), // frosted white glass over the dark bg
  paper: Color(0xFFEDEDF2),
  ink: Color(0xFFF4F5F9),
  dim: Color(0xFFA2A2B3),
  lilac: Color(0xFF9B8CFF),
  mint: Color(0xFF32E0A6),
  peach: Color(0xFFFF9B6B),
  yellow: Color(0xFFFFCC4D),
  pink: Color(0xFFFF5FA0),
  danger: Color(0xFFFF5C5C),
  track: Color(0x1EFFFFFF),
  blue: Color(0xFF0A84FF),
);

/// Context-free theme flag -- read directly by things that have no `BuildContext`
/// (e.g. `CustomPainter`s). [AppStore] keeps this in sync with the persisted setting
/// and calls `notifyListeners()` so the widget tree rebuilds when it flips.
final ValueNotifier<bool> gIsDark = ValueNotifier(false);

AppPalette get _p => gIsDark.value ? _dark : _light;

/// Same surface the app always used (`C.bg`, `C.ink`, ...), now resolved live against
/// whichever palette is active -- every existing `C.xxx` call site keeps working
/// unchanged and simply repaints in the right colours when the mode flips.
class C {
  static Color get bg => _p.bg;
  static Color get glass => _p.glass;
  static Color get paper => _p.paper;
  static Color get ink => _p.ink;
  static Color get dim => _p.dim;
  static Color get lilac => _p.lilac;
  static Color get mint => _p.mint;
  static Color get peach => _p.peach;
  static Color get yellow => _p.yellow;
  static Color get pink => _p.pink;
  static Color get danger => _p.danger;
  static Color get track => _p.track;
  static Color get blue => _p.blue;
}

const kFont = 'MetalMania';

TextStyle ts(double size, {Color? c, double h = 1.15, double ls = 0}) => TextStyle(
      fontFamily: kFont,
      fontSize: size,
      color: c ?? C.ink,
      height: h,
      letterSpacing: ls,
      decoration: TextDecoration.none,
      fontWeight: FontWeight.w400,
    );

/// A frosted glass card: tinted fill with a faint top-light sheen, a thin pale border
/// and a soft blurred shadow. Every call site that doesn't pass [c] gets the plain
/// glass surface; pass an accent colour (`C.mint`, `C.pink`, ...) for a tinted card.
BoxDecoration neo({Color? c, double r = 14, double sh = 5, double bw = 3}) {
  final fill = c ?? C.glass;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color.lerp(fill, Colors.white, .10)!, fill],
    ),
    border: Border.all(color: C.ink.withOpacity(.14), width: (bw * 0.4).clamp(1.0, 2.2)),
    borderRadius: BorderRadius.circular(r),
    boxShadow: sh <= 0
        ? null
        : [BoxShadow(color: Colors.black.withOpacity(gIsDark.value ? .38 : .14), blurRadius: sh * 2.4, offset: Offset(0, sh * 0.55))],
  );
}
