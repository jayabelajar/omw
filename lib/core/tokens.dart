import 'package:cupertino_ui/cupertino_ui.dart';

abstract final class AppColors {
  static const bg = Color(0xFF12161C);
  static const card = Color(0xFF1F242B);
  static const cardTop = Color(0xFF242A32);
  static const border = Color(0x0FFFFFFF); // white 6%

  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9AA0A8);

  static const lime = Color(0xFFC9F73A);
  static const green = Color(0xFF6BF54A);
  static const blue = Color(0xFF2196E8);
  static const coral = Color(0xFFF26464);
  static const pink = Color(0xFFF5004F);
  static const yellow = Color(0xFFF5F56A);

  static const track = Color(0xFF2A3038);
  static const navBarBg = Color(0xEB1D2229);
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
