import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppText {
  AppText._();

  static TextTheme textTheme(BuildContext context) {
    final base = Theme.of(context).textTheme;
    return GoogleFonts.interTextTheme(base).copyWith(
      titleLarge: GoogleFonts.inter(fontWeight: FontWeight.w700),
      bodyMedium: GoogleFonts.inter(height: 1.3),
    );
  }
}






