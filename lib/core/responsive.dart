import 'package:flutter/material.dart';

/// Retourne la largeur de l'écran en pixels.
double _width(BuildContext context) => MediaQuery.of(context).size.width;
/// Retourne la hauteur de l'écran en pixels.
double _height(BuildContext context) => MediaQuery.of(context).size.height;

/// Vrai si l'écran est considéré comme mobile (< 600px).
bool isMobile(BuildContext context) => _width(context) < 600;
/// Vrai si l'écran est considéré comme tablette (600-900px).
bool isTablet(BuildContext context) => _width(context) >= 600 && _width(context) < 900;
/// Vrai si l'écran est considéré comme desktop (>= 900px).
bool isDesktop(BuildContext context) => _width(context) >= 900;

/// Retourne un pourcentage de la largeur de l'écran.
double wp(BuildContext context, double percent) => _width(context) * percent / 100;
/// Retourne un pourcentage de la hauteur de l'écran.
double hp(BuildContext context, double percent) => _height(context) * percent / 100;

/// Taille de police responsive : desktop > tablette > mobile.
double responsiveFontSize(BuildContext context, {double mobile = 14, double tablet = 16, double desktop = 18}) {
  if (isDesktop(context)) return desktop;
  if (isTablet(context)) return tablet;
  return mobile;
}

/// Padding responsive selon la taille de l'écran.
EdgeInsets responsivePadding(BuildContext context) {
  if (isDesktop(context)) return const EdgeInsets.symmetric(horizontal: 48, vertical: 20);
  if (isTablet(context)) return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
  return const EdgeInsets.all(16);
}

/// Largeur de carte responsive : fixe sur desktop/tablette, pleine largeur sur mobile.
double responsiveCardWidth(BuildContext context) {
  if (isDesktop(context)) return 400;
  if (isTablet(context)) return 350;
  return double.infinity;
}
