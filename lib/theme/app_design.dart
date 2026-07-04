import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const double screenHorizontal = 20;
  static const double screenBottom = 100;
  static const double cardPadding = 16;
}

abstract final class AppRadius {
  static const double smallValue = 14;
  static const double mediumValue = 20;
  static const double largeValue = 28;

  static const BorderRadius small = BorderRadius.all(
    Radius.circular(smallValue),
  );

  static const BorderRadius medium = BorderRadius.all(
    Radius.circular(mediumValue),
  );

  static const BorderRadius large = BorderRadius.all(
    Radius.circular(largeValue),
  );
}
