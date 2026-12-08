// Stocks Dynasty — brand constants and the brand serif helper.
//
// These began in lib/main.dart with the Title Screen build and move
// here unchanged so every screen shares one definition: the Title
// Screen (main.dart) and the founding flow (founding.dart) both draw
// from this file.

import 'package:material_ui/material_ui.dart';

/// Brand constants, from the adopted brand record (Marketing brief v9–v11).
const Color kBrandNavy = Color(0xFF121758);
const Color kBrassGold = Color(0xFFD2A636);
const Color kPaperCream = Color(0xFFF3E9D2);
const Color kInkBrown = Color(0xFF3E2F23);

/// The constant brand face: Source Serif 4, bundled with the app
/// from Adobe's open-source release (SIL Open Font License 1.1;
/// the license stands at assets/fonts/OFL.txt) and declared in
/// the pubspec. The fallback chain stands behind the bundled
/// family for any platform or moment the bundle cannot serve.
const String kBrandSerifFamily = 'Source Serif 4';
const List<String> kBrandSerifFallback = <String>[
  'Georgia',
  'Times New Roman',
  'serif',
];

TextStyle brandSerif({
  required double fontSize,
  Color? color,
  FontWeight fontWeight = FontWeight.w400,
  double? letterSpacing,
  double? height,
}) {
  return TextStyle(
    fontFamily: kBrandSerifFamily,
    fontFamilyFallback: kBrandSerifFallback,
    fontSize: fontSize,
    color: color,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    height: height,
  );
}
