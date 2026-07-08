import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Construye el ThemeData de la app exclusivamente desde los design tokens.
/// Ningún widget debería declarar colores/tamaños propios: o los toma del
/// Theme o directamente de los tokens.
abstract final class AppTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      secondary: AppColors.accent,
      onSecondary: AppColors.background,
      error: AppColors.danger,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceRaised,
      outline: AppColors.outline,
    );

    const display = TextStyle(
      fontFamily: AppFonts.display,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      fontSize: AppTextSizes.display,
      letterSpacing: 1.2,
    );
    const body = TextStyle(
      fontFamily: AppFonts.body,
      color: AppColors.textPrimary,
      fontSize: AppTextSizes.body,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: TextTheme(
        displaySmall: display,
        headlineMedium: display.copyWith(fontSize: AppTextSizes.headline),
        titleMedium: display.copyWith(
          fontSize: AppTextSizes.title,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: display.copyWith(
          fontSize: AppTextSizes.title,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: body,
        bodySmall: body.copyWith(
          fontSize: AppTextSizes.caption,
          color: AppColors.textSecondary,
        ),
        labelLarge: body.copyWith(fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        labelStyle: const TextStyle(
          fontFamily: AppFonts.body,
          color: AppColors.textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w600,
          fontSize: AppTextSizes.title,
          color: AppColors.textPrimary,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
