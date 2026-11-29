import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';

class TTextTheme {
  TTextTheme._();

  static TextTheme lightTextTheme = TextTheme(
    // Headers
    headlineLarge: TextStyle().copyWith(fontSize: 22.0, fontWeight: FontWeight.bold, color: TAppColors.primary ),
    headlineMedium: TextStyle().copyWith(fontSize: 14.0, fontWeight: FontWeight.normal, color: TAppColors.primary ),

    // sectionTitle
    titleMedium: TextStyle().copyWith(fontSize: 16.0, fontWeight: FontWeight.bold, color: TAppColors.primary),
    // sectionShowDetails
    titleSmall: TextStyle().copyWith(fontSize: 16.0, fontWeight: FontWeight.normal, color: TAppColors.secondary),

    bodyMedium: TextStyle().copyWith(fontSize: 16.0, fontWeight: FontWeight.normal, color: TAppColors.text),
 
    labelLarge: TextStyle().copyWith(fontSize: 18, fontWeight: FontWeight.w500),
    labelMedium: TextStyle().copyWith(fontSize: 14, fontWeight: FontWeight.w500),

    // placeHolder

    // notificationTitle

    //====================================//
    // Cards
    // bigCardsHeader
    // bigCardsPrice
    // bigCardsChange

    // CardsHeader
    // cardsPrice
    // cardsDetails
    // cardsDetailsNotification

    // cardsHeaderProfile

    // vehicleDetailsCardTitle
    // vehicleDetailsCardInfo
    // vehicleDetailsExtraInfoSection

    // Btns
    // bBtnFilled
    // bBtn
    // sBtnFilled
    // sBtn
    // cancelBtnFilled
    // cancelBtn

    // Badges
    // sNew
    // bNew
    // sPreOwned
    // bPreOwned

    // filterSelected
    // filter

  );
}