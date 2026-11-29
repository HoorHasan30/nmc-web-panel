import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/theme/custom_themes/text_theme.dart';

class TAppTheme {
  TAppTheme._(); //private constructor

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'DM Sans',
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: TAppColors.primary,
      secondary: TAppColors.secondary,
      surface: TAppColors.background,
      onSurface: TAppColors.text,
      error: TAppColors.cancel,
    ),
    scaffoldBackgroundColor: TAppColors.background,
    textTheme: TTextTheme.lightTextTheme,

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: TAppColors.primary,
        foregroundColor: TAppColors.background,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TAppColors.primary,
        side: const BorderSide(color: TAppColors.primary),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData();
}
