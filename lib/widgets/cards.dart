import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import 'buttons.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    this.onTap,
    this.showArrow = false,
    this.trailing,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.borderColor,
    required this.child,
  });

  final IconData? icon;
  final String? title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showArrow;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.cardTop, AppColors.card],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor ?? AppColors.border, width: 1),
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || icon != null || showArrow || trailing != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: AppSpacing.iconButtonSize,
                      height: AppSpacing.iconButtonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.bg.withValues(alpha: 0.5),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Icon(
                        icon,
                        size: AppSpacing.iconSize,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (title != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title!,
                            style: AppTextStyles.cardTitle(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: AppTextStyles.caption(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    const Spacer(),
                  ?trailing,
                  if (showArrow && trailing == null)
                    CircleIconButton(
                      icon: CupertinoIcons.arrow_up_right,
                      semanticLabel: title ?? 'Open',
                      onPressed: onTap,
                    ),
                ],
              ),
            ),
          child,
        ],
      ),
    );

    if (onTap == null) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      child: content,
    );
  }
}

class SquareCard extends StatelessWidget {
  const SquareCard({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.caption,
    this.iconColor = AppColors.textPrimary,
    this.iconBgColor,
    this.accentBorder,
    this.trailing,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final String value;
  final String caption;
  final Color iconColor;
  final Color? iconBgColor;
  final Color? accentBorder;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      constraints: const BoxConstraints(minHeight: 142),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.cardTop, AppColors.card],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: accentBorder ?? AppColors.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.body(AppColors.textPrimary).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Container(
                    width: AppSpacing.iconButtonSize,
                    height: AppSpacing.iconButtonSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconBgColor ?? AppColors.bg.withValues(alpha: 0.5),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      icon,
                      size: AppSpacing.iconSize,
                      color: iconColor,
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.cardTitle(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                caption,
                style: AppTextStyles.caption(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) return card;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      child: card,
    );
  }
}
