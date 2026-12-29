import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/feedback.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.deviceActions});
  final Map<String, VoidCallback>? deviceActions;

  void _showPinDialog(BuildContext context, WidgetRef ref, String currentPin) {
    final controller = TextEditingController(text: currentPin);
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Watch PIN'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            placeholder: '4-digit PIN',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              final s = ref.read(watchControllerProvider).settings;
              ref
                  .read(watchControllerProvider.notifier)
                  .updateSettings(
                    s.copyWith(
                      pinEnabled: true,
                      pinCode: controller.text.isEmpty
                          ? '2580'
                          : controller.text,
                    ),
                  );
              Navigator.of(ctx).pop();
              AppToast.show(context, 'Watch PIN updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final s = watch.settings;
    final notifier = ref.read(watchControllerProvider.notifier);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const CupertinoSliverNavigationBar(
            largeTitle: Text('Settings'),
            border: null,
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 110),
            sliver: SliverList.list(
              children: [
                if (deviceActions != null) ...[
                  CupertinoListSection.insetGrouped(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: 6,
                    ),
                    header: Text('DEVICE', style: AppTextStyles.caption()),
                    backgroundColor: AppColors.bg,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    children: [
                      for (final item in deviceActions!.entries)
                        CupertinoListTile(
                          title: Text(item.key),
                          trailing: const CupertinoListTileChevron(),
                          onTap: item.value,
                        ),
                    ],
                  ),
                ] else ...[
                  CupertinoListSection.insetGrouped(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: 6,
                    ),
                    header: Text(
                      'DISPLAY & BRIGHTNESS',
                      style: AppTextStyles.caption(),
                    ),
                    backgroundColor: AppColors.bg,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    children: [
                      CupertinoListTile(
                        title: Text('Brightness', style: AppTextStyles.body()),
                        subtitle: SizedBox(
                          width: double.infinity,
                          child: CupertinoSlider(
                            value: s.brightness,
                            activeColor: AppColors.lime,
                            onChanged: watch.isConnected
                                ? (v) => notifier.updateSettings(
                                    s.copyWith(brightness: v),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      CupertinoListTile(
                        title: Text(
                          'Always-On Display',
                          style: AppTextStyles.body(),
                        ),
                        trailing: CupertinoSwitch(
                          value: s.alwaysOnDisplay,
                          activeTrackColor: AppColors.lime,
                          onChanged: watch.isConnected
                              ? (v) {
                                  HapticFeedback.lightImpact();
                                  notifier.updateSettings(
                                    s.copyWith(alwaysOnDisplay: v),
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: 6,
                    ),
                    header: Text('PREFERENCES', style: AppTextStyles.caption()),
                    backgroundColor: AppColors.bg,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    children: [
                      CupertinoListTile(
                        title: Text(
                          'Sound & Vibration',
                          style: AppTextStyles.body(),
                        ),
                        trailing: CupertinoSwitch(
                          value: s.soundAndVibration,
                          activeTrackColor: AppColors.lime,
                          onChanged: (v) {
                            HapticFeedback.lightImpact();
                            notifier.updateSettings(
                              s.copyWith(soundAndVibration: v),
                            );
                          },
                        ),
                      ),
                      CupertinoListTile(
                        title: Text(
                          'Battery Saver',
                          style: AppTextStyles.body(),
                        ),
                        trailing: CupertinoSwitch(
                          value: s.batterySaver,
                          activeTrackColor: AppColors.lime,
                          onChanged: (v) {
                            HapticFeedback.lightImpact();
                            notifier.updateSettings(
                              s.copyWith(batterySaver: v),
                            );
                          },
                        ),
                      ),
                      CupertinoListTile(
                        title: Text(
                          'Connectivity (Wi-Fi)',
                          style: AppTextStyles.body(),
                        ),
                        trailing: CupertinoSwitch(
                          value: s.wifiEnabled,
                          activeTrackColor: AppColors.lime,
                          onChanged: (v) {
                            HapticFeedback.lightImpact();
                            notifier.updateSettings(s.copyWith(wifiEnabled: v));
                          },
                        ),
                      ),
                      CupertinoListTile(
                        title: Text(
                          'Security (PIN)',
                          style: AppTextStyles.body(),
                        ),
                        additionalInfo: Text(
                          s.pinEnabled ? 'On' : 'Off',
                          style: AppTextStyles.caption(),
                        ),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () => _showPinDialog(context, ref, s.pinCode),
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: 6,
                    ),
                    header: Text('ABOUT', style: AppTextStyles.caption()),
                    backgroundColor: AppColors.bg,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(color: AppColors.border),
                    ),
                    children: [
                      _AboutRow(label: 'Name', value: watch.deviceName),
                      _AboutRow(label: 'Model', value: watch.model),
                      _AboutRow(label: 'Firmware', value: watch.firmware),
                      _AboutRow(label: 'Serial', value: watch.serial),
                      CupertinoListTile(
                        title: Text(
                          'Software Update',
                          style: AppTextStyles.body(),
                        ),
                        additionalInfo: Text(
                          watch.update.available
                              ? 'v${watch.update.version}'
                              : 'Up to date',
                          style: AppTextStyles.caption(
                            watch.update.available
                                ? AppColors.lime
                                : AppColors.textSecondary,
                          ),
                        ),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () => context.push('/update'),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      16,
                      AppSpacing.screenPadding,
                      0,
                    ),
                    child: DangerButton(
                      label: 'Unpair Watch',
                      icon: CupertinoIcons.xmark_circle_fill,
                      onPressed: () async {
                        final confirmed = await showConfirmSheet(
                          context,
                          title: 'Unpair Demo Watch?',
                          message: 'This clears local companion preferences and returns to pairing.',
                          confirmLabel: 'Unpair Watch',
                          isDestructive: true,
                        );
                        if (confirmed) {
                          await notifier.unpairWatch();
                          if (context.mounted) context.go('/pairing');
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      title: Text(label, style: AppTextStyles.body()),
      additionalInfo: Text(value, style: AppTextStyles.caption()),
    );
  }
}
