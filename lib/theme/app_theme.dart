
import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    scaffoldBackgroundColor: const Color(0xFF101512),

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFB7F36B),
      secondary: Color(0xFF82C94D),
      surface: Color(0xFF1B241F),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF101512),
      foregroundColor: Colors.white,
      elevation: 0,
    ),

    cardTheme: CardThemeData(
      color: const Color(0xFF1B241F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}
