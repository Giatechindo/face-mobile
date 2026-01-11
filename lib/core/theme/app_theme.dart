import 'package:flutter/material.dart';

/// Centralized color palette for the app
class AppColors {
  // Primary colors
  static const primary = Color(0xFF6366F1);
  static const primaryDark = Color(0xFF8B5CF6);
  static const primaryLight = Color(0xFFA5B4FC);
  
  // Status colors
  static const success = Color(0xFF10B981);
  static const successDark = Color(0xFF059669);
  static const error = Color(0xFFEF4444);
  static const errorDark = Color(0xFFDC2626);
  static const warning = Color(0xFFF59E0B);
  static const warningDark = Color(0xFFD97706);
  static const info = Color(0xFF3B82F6);
  
  // Background colors
  static const background = Color(0xFF1A1A2E);
  static const backgroundDark = Color(0xFF16213E);
  static const backgroundLight = Color(0xFF0F3460);
  static const surface = Color(0xFF1A1A2E);
  
  // Text colors
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB0B0B0);
  static const textMuted = Color(0xFF6B7280);
  
  // Gradient presets
  static const primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const successGradient = LinearGradient(
    colors: [success, successDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const backgroundGradient = LinearGradient(
    colors: [backgroundDark, background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

/// Consistent spacing values
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Border radius presets
class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double full = 100;
  
  static BorderRadius get smallRadius => BorderRadius.circular(sm);
  static BorderRadius get mediumRadius => BorderRadius.circular(md);
  static BorderRadius get largeRadius => BorderRadius.circular(lg);
  static BorderRadius get xlRadius => BorderRadius.circular(xl);
  static BorderRadius get circleRadius => BorderRadius.circular(full);
}

/// Box shadow presets
class AppShadows {
  static BoxShadow primaryGlow({double opacity = 0.3}) => BoxShadow(
    color: AppColors.primary.withOpacity(opacity),
    blurRadius: 20,
    spreadRadius: 2,
  );
  
  static BoxShadow successGlow({double opacity = 0.3}) => BoxShadow(
    color: AppColors.success.withOpacity(opacity),
    blurRadius: 20,
    spreadRadius: 2,
  );
  
  static BoxShadow subtle = BoxShadow(
    color: Colors.black.withOpacity(0.1),
    blurRadius: 10,
    offset: const Offset(0, 4),
  );
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
  );
}
