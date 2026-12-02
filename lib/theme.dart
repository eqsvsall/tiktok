import 'package:flutter/material.dart';

/// Palet sama persis dengan website (soft neo brutalism)
class C {
  static const bg = Color(0xFFF6F1E7);
  static const paper = Color(0xFFFFFAF0);
  static const ink = Color(0xFF1B1B1B);
  static const dim = Color(0xFF5B564C);
  static const lilac = Color(0xFFC8B6FF);
  static const mint = Color(0xFFB5F2D0);
  static const peach = Color(0xFFFFC8A2);
  static const yellow = Color(0xFFFFE27A);
  static const pink = Color(0xFFFFB8D9);
  static const danger = Color(0xFFFFB4A8);
  static const track = Color(0xFFE6DFCF);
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

BoxDecoration neo({Color c = C.paper, double r = 14, double sh = 5, double bw = 3}) => BoxDecoration(
      color: c,
      border: Border.all(color: C.ink, width: bw),
      borderRadius: BorderRadius.circular(r),
      boxShadow: [BoxShadow(color: C.ink, offset: Offset(sh, sh))],
    );
