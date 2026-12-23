import 'package:flutter/material.dart';

/// 设计令牌：与 prototype/tokens.md 一一对应，禁止在页面里写裸数值。
class WColor {
  WColor._();

  static const primary = Color(0xFFC0432C);
  static const onPrimary = Color(0xFFFFFDF7);
  static const secondary = Color(0xFF2F5D50);
  static const surface = Color(0xFFFFFDF7);
  static const onSurface = Color(0xFF1C1A17);
  static const surfaceVariant = Color(0xFFF4F1E8);
  static const outline = Color(0xFFC9C3B3);
  static const error = Color(0xFFB3261E);

  static const darkSurface = Color(0xFF1E1B18);
  static const darkOnSurface = Color(0xFFEFE9DB);
  static const darkSurfaceVariant = Color(0xFF161310);
  static const darkOutline = Color(0xFF4A443B);
  static const darkPrimary = Color(0xFFE0715C);
}

class WSpace {
  WSpace._();

  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 24;
  static const double x6 = 32;
  static const double x7 = 40;
  static const double x8 = 48;
  static const double x9 = 56;
  static const double x10 = 64;
}

class WRadius {
  WRadius._();

  static const double r1 = 4;
  static const double r2 = 8;
  static const double r3 = 12;
  static const double r4 = 20;
  static const double pill = 999;
}

class WSize {
  WSize._();

  static const double canvasW = 375;
  static const double canvasH = 812;
  static const double statusBar = 44;
  static const double appBar = 56;
  static const double navBar = 80;
  static const double safeBottom = 34;
  static const double pagePadding = 20;

  static const double button = 40;
  static const double field = 56;
  static const double listItem = 72;
  static const double card = 96;
  static const double cardSmall = 64;
  static const double tab = 48;
  static const double chip = 24;
}

class WType {
  WType._();

  static const h1 = TextStyle(fontSize: 24, height: 1.34, fontWeight: FontWeight.w700);
  static const h2 = TextStyle(fontSize: 22, height: 1.36, fontWeight: FontWeight.w700);
  static const title = TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 14, height: 1.43);
  static const caption = TextStyle(fontSize: 12, height: 1.33);
}
