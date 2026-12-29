import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tokens.dart';

abstract final class AppTextStyles {
  static TextStyle hero([Color color = AppColors.textPrimary]) =>
      GoogleFonts.quicksand(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.15,
        letterSpacing: -0.5,
      );

  static TextStyle title([Color color = AppColors.textPrimary]) =>
      GoogleFonts.quicksand(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.2,
      );

  static TextStyle cardTitle([Color color = AppColors.textPrimary]) =>
      GoogleFonts.quicksand(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.25,
      );

  static TextStyle body([Color color = AppColors.textPrimary]) =>
      GoogleFonts.quicksand(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.35,
      );

  static TextStyle caption([Color color = AppColors.textSecondary]) =>
      GoogleFonts.quicksand(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.3,
      );
}

CupertinoThemeData buildAppTheme() {
  return CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.lime,
    primaryContrastingColor: AppColors.bg,
    scaffoldBackgroundColor: AppColors.bg,
    barBackgroundColor: AppColors.bg.withValues(alpha: 0.92),
    textTheme: CupertinoTextThemeData(
      textStyle: AppTextStyles.body(),
      navTitleTextStyle: AppTextStyles.cardTitle(),
      navLargeTitleTextStyle: AppTextStyles.hero(),
      actionTextStyle: AppTextStyles.body(AppColors.lime),
      tabLabelTextStyle: AppTextStyles.caption(),
      pickerTextStyle: AppTextStyles.title(),
      dateTimePickerTextStyle: AppTextStyles.title(),
    ),
  );
}
