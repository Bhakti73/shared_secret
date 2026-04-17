import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  static TextStyle display({Color? color}) => GoogleFonts.dmSerifDisplay(
    fontSize: 22,
    fontWeight: FontWeight.normal,
    color: color ?? textPrimary,
  );

  static TextStyle displayItalic({Color? color}) => GoogleFonts.dmSerifDisplay(
    fontSize: 22,
    fontWeight: FontWeight.normal,
    fontStyle: FontStyle.italic,
    color: color ?? textMuted,
  );

  static TextStyle body({double size = 14, Color? color, FontWeight weight = FontWeight.normal}) => GoogleFonts.dmSans(
    fontSize: size,
    fontWeight: weight,
    color: color ?? textPrimary,
  );

  static TextStyle mono({double size = 10, Color? color, FontWeight weight = FontWeight.w500, double letterSpacing = 0.08}) => GoogleFonts.ibmPlexMono(
    fontSize: size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: color ?? textMuted,
  );

  static TextStyle label({Color? color}) => GoogleFonts.ibmPlexMono(
    fontSize: 9,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: color ?? textDim,
  );

  static TextStyle badge({Color? color}) => GoogleFonts.ibmPlexMono(
    fontSize: 8,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.05,
    color: color ?? textMuted,
  );
}
