import 'package:flutter/material.dart';

class C {
  static bool dark = false;
  static Color _c(int l, int d) => Color(dark ? d : l);
  static Color get bg => _c(0xFFF4F5F9, 0xFF0E0F13);
  static Color get paper => _c(0xFFFFFFFF, 0xFF191B21);
  static Color get ink => _c(0xFF16181C, 0xFFF1F2F5);
  static Color get dim => _c(0xFF5F636B, 0xFF9BA0AB);
  static Color get track => _c(0xFFECEEF3, 0xFF262932);
  static Color get pink => const Color(0xFFE8305A);
  static Color get mint => _c(0xFFDDF5EC, 0xFF173B33);
  static Color get yellow => _c(0xFFFFF1CC, 0xFF3D3318);
  static Color get lilac => _c(0xFFE9E5FF, 0xFF2B2749);
  static Color get peach => _c(0xFFFFE6D8, 0xFF42291D);
  static Color get danger => _c(0xFFFFE1E1, 0xFF46202A);
}

TextStyle ts(double size, {Color? c, double h = 1.25}) => TextStyle(
      fontSize: size * .82, color: c ?? C.ink, height: h, decoration: TextDecoration.none,
      fontWeight: size >= 22 ? FontWeight.w700 : FontWeight.w500,
    );

BoxDecoration box({Color? c, double r = 20, double sh = 5}) => BoxDecoration(
      color: c ?? C.paper,
      borderRadius: BorderRadius.circular(r),
      boxShadow: sh == 0 ? null : [BoxShadow(color: Color(C.dark ? 0x55000000 : 0x14101828), blurRadius: sh * 4, offset: Offset(0, sh))],
    );
