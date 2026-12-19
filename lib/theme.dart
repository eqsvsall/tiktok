import 'package:flutter/material.dart';

/// Dark "Liquid Glass" palette (iOS 26 style): near-black base, translucent glass
/// surfaces, soft elevation shadows, a vivid accent set for chips and buttons.
class C {
  static const bg = Color(0xFF0A0A0F);
  /// translucent glass fill -- the default surface for plain cards (neo()'s default)
  static const glass = Color(0x14FFFFFF);
  /// opaque soft off-white -- used where real legibility is needed (text/buttons/fields)
  static const paper = Color(0xFFEDEDF2);
  /// near-white -- default text colour and the soft border/stroke colour
  static const ink = Color(0xFFF4F5F9);
  static const dim = Color(0xFFA2A2B3);
  static const lilac = Color(0xFF9B8CFF);
  static const mint = Color(0xFF32E0A6);
  static const peach = Color(0xFFFF9B6B);
  static const yellow = Color(0xFFFFCC4D);
  static const pink = Color(0xFFFF5FA0);
  static const danger = Color(0xFFFF5C5C);
  /// translucent track -- inactive toggle/progress background, image placeholders
  static const track = Color(0x1EFFFFFF);
  /// iOS 26 "Liquid Glass" system-blue accent -- the floating nav bar's selection colour
  static const blue = Color(0xFF0A84FF);
}

const kFont = 'MetalMania';

TextStyle ts(double size, {Color c = C.ink, double h = 1.15, double ls = 0}) => TextStyle(
      fontFamily: kFont,
      fontSize: size,
      color: c,
      height: h,
      letterSpacing: ls,
      decoration: TextDecoration.none,
      fontWeight: FontWeight.w400,
    );

/// A frosted "glass" card: a soft tinted fill with a faint top-light sheen, a thin
/// pale border and a soft blurred elevation shadow -- replaces the old hard-offset
/// glass card look everywhere it's used, with no call sites needing to change.
BoxDecoration neo({Color c = C.glass, double r = 14, double sh = 5, double bw = 3}) => BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(c, Colors.white, .08)!, c],
      ),
      border: Border.all(color: C.ink.withOpacity(.14), width: (bw * 0.4).clamp(1.0, 2.2)),
      borderRadius: BorderRadius.circular(r),
      boxShadow: sh <= 0
          ? null
          : [BoxShadow(color: Colors.black.withOpacity(.38), blurRadius: sh * 2.4, offset: Offset(0, sh * 0.55))],
    );
