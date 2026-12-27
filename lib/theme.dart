import 'package:material_ui/material_ui.dart';

/// The colours of the original 2021 design.
abstract final class AmaanColors {
  static const coral = Color(0xFFFD8080);
  static const gold = Color(0xFFFBD079);
  static const purple = Color(0xFF7C4DFF);
  static const paper = Color(0xFFFAFCFE);
  static const ink = Color(0xFF221D23);
  static const quiet = Color(0xFF6B6470);

  /// A deeper coral that white or paper text and small text can sit on.
  static const alarm = Color(0xFFC62F3D);
  static const blush = Color(0xFFFFECEA);

  static const sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFD8080), Color(0xFFFB8580), Color(0xFFFBD079)],
  );
}

ThemeData amaanTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AmaanColors.coral,
    primary: AmaanColors.alarm,
    surface: AmaanColors.paper,
    onSurface: AmaanColors.ink,
    onSurfaceVariant: AmaanColors.quiet,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: AmaanColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: AmaanColors.paper,
      foregroundColor: AmaanColors.ink,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AmaanColors.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x33221D23),
      margin: EdgeInsets.zero,
      shape: shape,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
