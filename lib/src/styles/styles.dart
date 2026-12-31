import 'package:material_ui/material_ui.dart';

/// Shared spacing and layout constants inspired by lichess-org/mobile/lib/src/styles/styles.dart.
class Styles {
  Styles._();

  static const EdgeInsets horizontalPadding = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsets bodyPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const EdgeInsets cardPadding = EdgeInsets.all(14);
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(14));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(10));

  static const double sectionGap = 18;
  static const double cardGap = 10;

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const TextStyle statValue = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );

  static const TextStyle monoStyle = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w600,
  );
}
