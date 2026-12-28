import 'package:flutter/widgets.dart';

/// Centralized border radius tokens for TechHub+ components.
abstract final class AppRadii {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;

  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius largeCard = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius hero = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));
}
