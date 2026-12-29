import 'package:cupertino_ui/cupertino_ui.dart';

abstract final class AppColors {
  static const bg = Color(0xFF081326);
  static const card = Color(0xFF11233A);
  static const cardTop = Color(0xFF172F4A);
  static const border = Color(0x0FFFFFFF); // white 6%

  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFA3B8CF);

  static const lime = Color(0xFF62D9FF);
  static const green = Color(0xFF6BF54A);
  static const blue = Color(0xFF2196E8);
  static const coral = Color(0xFFF26464);
  static const pink = Color(0xFFF5004F);
  static const yellow = Color(0xFFF5F56A);

  static const track = Color(0xFF203951);
  static const navBarBg = Color(0xEB102138);
}

abstract final class AppSpacing {
  static const double screenPadding = 16;
  static const double cardGap = 8;
  static const double cardPadding = 16;
  static const double cardRadius = 24;
  static const double pillRadius = 999;
  static const double iconButtonSize = 44;
  static const double iconSize = 20;
}

abstract final class AppMotion {
  static const Duration pageTransition = Duration(milliseconds: 250);
  static const Duration ringAnimation = Duration(milliseconds: 800);
  static const Curve easeOut = Curves.easeOut;
}
