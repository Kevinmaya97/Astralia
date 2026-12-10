import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF090713);
  static const surface = Color(0xFF130D24);
  static const violetDeep = Color(0xFF24143D);
  static const violet = Color(0xFF8B5CF6);
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFF5D98B);
  static const text = Color(0xFFF5F0FF);
  static const muted = Color(0xFFA9A0BC);
}

abstract final class AppTheme {
  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: Brightness.dark,
      surface: AppColors.surface,
      primary: AppColors.gold,
      onPrimary: AppColors.background,
      onSurface: AppColors.text,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      textTheme: ThemeData.dark().textTheme.copyWith(
        headlineLarge: const TextStyle(
          fontFamily: 'Playfair Display',
          color: AppColors.text,
          fontSize: 32,
          fontWeight: FontWeight.w600,
          height: 1.15,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Playfair Display',
          color: AppColors.text,
          fontSize: 25,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0x44D4AF37)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.violetDeep,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, color: AppColors.text),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.goldLight
                : AppColors.muted,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
