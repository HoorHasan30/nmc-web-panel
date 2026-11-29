import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';
import 'package:nmc_panel/util/theme/theme.dart';

class TPanelTheme {
  TPanelTheme._();

  static ThemeData get light {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    const textStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);

    return TAppTheme.lightTheme.copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: TAppColors.primary,
          foregroundColor: TAppColors.background,
          minimumSize: const Size.fromHeight(44),
          shape: shape,
          textStyle: textStyle,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: TAppColors.primary,
          side: const BorderSide(color: TAppColors.primary),
          minimumSize: const Size.fromHeight(44),
          shape: shape,
          textStyle: textStyle,
        ),
      ),
    );
  }
}