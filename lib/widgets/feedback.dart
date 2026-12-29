import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import 'buttons.dart';

Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool isDestructive = false,
}) async {
  HapticFeedback.lightImpact();
  final result = await showCupertinoModalPopup<bool>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(title),
      message: Text(message),
      actions: [
        CupertinoActionSheetAction(
          isDestructiveAction: isDestructive,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDefaultAction: true,
        onPressed: () => Navigator.of(ctx).pop(false),
        child: const Text('Cancel'),
      ),
    ),
  );
  return result ?? false;
}

class AppToast {
  static OverlayEntry? _activeEntry;

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    _activeEntry?.remove();
    _activeEntry = null;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(ctx).padding.top + 12,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardTop,
                borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                border: Border.all(
                  color: isError ? AppColors.coral : AppColors.lime,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: CupertinoColors.black.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isError
                        ? CupertinoIcons.exclamationmark_circle_fill
                        : CupertinoIcons.check_mark_circled_solid,
                    size: 18,
                    color: isError ? AppColors.coral : AppColors.lime,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      message,
                      style: AppTextStyles.body(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (_activeEntry == entry) {
        entry.remove();
        _activeEntry = null;
      }
    });
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bg,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 26, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: AppTextStyles.cardTitle(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: AppTextStyles.body(AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            PrimaryButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

class GlobalStatusBanners extends StatelessWidget {
  const GlobalStatusBanners({
    super.key,
    required this.isConnected,
    required this.isSyncing,
    required this.syncProgress,
    required this.isLowBattery,
    required this.batteryPercent,
    required this.onReconnect,
  });

  final bool isConnected;
  final bool isSyncing;
  final double syncProgress;
  final bool isLowBattery;
  final int batteryPercent;
  final VoidCallback onReconnect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!isConnected)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.coral.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.bluetooth,
                    color: AppColors.coral,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Watch Disconnected',
                          style: AppTextStyles.body(AppColors.coral).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Watch controls are disabled until reconnected.',
                          style: AppTextStyles.caption(AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    color: AppColors.coral,
                    borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                    minimumSize: const Size(44, 36),
                    onPressed: onReconnect,
                    child: Text(
                      'Reconnect',
                      style: AppTextStyles.caption(AppColors.bg).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (isSyncing)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardTop,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.lime.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const CupertinoActivityIndicator(color: AppColors.lime),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Syncing with Demo Watch... ${(syncProgress * 100).round()}%',
                      style: AppTextStyles.body(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (isLowBattery)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.yellow.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(color: AppColors.yellow.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.battery_25,
                    color: AppColors.yellow,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Low battery ($batteryPercent%). Charge Demo Watch soon.',
                      style: AppTextStyles.body(AppColors.yellow),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
