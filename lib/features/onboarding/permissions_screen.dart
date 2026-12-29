import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final perms = watch.permissions;
    final notifier = ref.read(watchControllerProvider.notifier);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Permissions', style: AppTextStyles.hero()),
                        const SizedBox(height: 6),
                        Text(
                          'Allow OhMyWatch to sync with your Demo Watch. Bluetooth is required.',
                          style: AppTextStyles.body(AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CupertinoListSection.insetGrouped(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: 6,
                    ),
                    backgroundColor: AppColors.bg,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    children: [
                      _PermissionRow(
                        icon: CupertinoIcons.bluetooth,
                        iconColor: AppColors.blue,
                        title: 'Bluetooth (Required)',
                        subtitle:
                            'Maintains low-energy link for sync and controls.',
                        value: perms.bluetooth,
                        onChanged: (v) =>
                            notifier.updatePermission(bluetooth: v),
                      ),
                      _PermissionRow(
                        icon: CupertinoIcons.bell_fill,
                        iconColor: AppColors.coral,
                        title: 'Notifications',
                        subtitle:
                            'Mirrors phone alerts, calls, and calendar events.',
                        value: perms.notifications,
                        onChanged: (v) =>
                            notifier.updatePermission(notifications: v),
                      ),
                      _PermissionRow(
                        icon: CupertinoIcons.location_fill,
                        iconColor: AppColors.lime,
                        title: 'Location',
                        subtitle:
                            'Supports Find Watch and weather complications.',
                        value: perms.location,
                        onChanged: (v) =>
                            notifier.updatePermission(location: v),
                      ),
                      _PermissionRow(
                        icon: CupertinoIcons.heart_fill,
                        iconColor: AppColors.pink,
                        title: 'Health Data',
                        subtitle:
                            'Displays heart rate, steps, sleep, and SpO2 trends.',
                        value: perms.healthData,
                        onChanged: (v) =>
                            notifier.updatePermission(healthData: v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  if (!perms.bluetooth)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Turn on Bluetooth to continue',
                        style: AppTextStyles.caption(AppColors.coral),
                      ),
                    ),
                  PrimaryButton(
                    label: 'Continue',
                    onPressed: perms.bluetooth
                        ? () async {
                            await notifier.completePermissions();
                            if (context.mounted) context.go('/home');
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title, style: AppTextStyles.body()),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption(),
        maxLines: 2,
      ),
      trailing: CupertinoSwitch(
        value: value,
        activeTrackColor: AppColors.lime,
        onChanged: (v) {
          HapticFeedback.lightImpact();
          onChanged(v);
        },
      ),
    );
  }
}
