import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  String _formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _pickTime(
    BuildContext context, {
    required int hour,
    required int minute,
    required void Function(int h, int m) onSelected,
  }) {
    var temp = DateTime(2026, 1, 1, hour, minute);
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 280,
        color: AppColors.card,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    onPressed: () {
                      onSelected(temp.hour, temp.minute);
                      Navigator.of(ctx).pop();
                    },
                    child: Text(
                      'Done',
                      style: AppTextStyles.body(AppColors.lime).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  initialDateTime: temp,
                  onDateTimeChanged: (dt) => temp = dt,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final n = watch.notifications;
    final notifier = ref.read(watchControllerProvider.notifier);
    final childrenEnabled = n.mirrorPhone && watch.isConnected;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PageHeader(title: 'Notifications'),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.only(bottom: 32),
                children: [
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
                      CupertinoListTile(
                        title: Text(
                          'Mirror phone notifications',
                          style: AppTextStyles.body(),
                        ),
                        subtitle: Text(
                          'Forward alerts from your phone to Demo Watch',
                          style: AppTextStyles.caption(),
                        ),
                        trailing: CupertinoSwitch(
                          value: n.mirrorPhone,
                          activeTrackColor: AppColors.lime,
                          onChanged: watch.isConnected
                              ? (v) {
                                  HapticFeedback.lightImpact();
                                  notifier.updateNotifications(
                                    n.copyWith(mirrorPhone: v),
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                  IgnorePointer(
                    ignoring: !childrenEnabled,
                    child: Opacity(
                      opacity: childrenEnabled ? 1.0 : 0.45,
                      child: Column(
                        children: [
                          CupertinoListSection.insetGrouped(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenPadding,
                              vertical: 6,
                            ),
                            header: Text('APPS', style: AppTextStyles.caption()),
                            backgroundColor: AppColors.bg,
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.cardRadius,
                              ),
                              border: Border.all(color: AppColors.border),
                            ),
                            children: [
                              _ToggleRow(
                                icon: CupertinoIcons.chat_bubble_fill,
                                title: 'Messages',
                                value: n.messages,
                                onChanged: (v) => notifier.updateNotifications(
                                  n.copyWith(messages: v),
                                ),
                              ),
                              _ToggleRow(
                                icon: CupertinoIcons.phone_fill,
                                title: 'Calls',
                                value: n.calls,
                                onChanged: (v) => notifier.updateNotifications(
                                  n.copyWith(calls: v),
                                ),
                              ),
                              _ToggleRow(
                                icon: CupertinoIcons.mail_solid,
                                title: 'Email',
                                value: n.email,
                                onChanged: (v) => notifier.updateNotifications(
                                  n.copyWith(email: v),
                                ),
                              ),
                              _ToggleRow(
                                icon: CupertinoIcons.calendar,
                                title: 'Calendar',
                                value: n.calendar,
                                onChanged: (v) => notifier.updateNotifications(
                                  n.copyWith(calendar: v),
                                ),
                              ),
                            ],
                          ),
                          CupertinoListSection.insetGrouped(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenPadding,
                              vertical: 6,
                            ),
                            header: Text(
                              'HAPTICS & SCHEDULE',
                              style: AppTextStyles.caption(),
                            ),
                            backgroundColor: AppColors.bg,
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.cardRadius,
                              ),
                              border: Border.all(color: AppColors.border),
                            ),
                            children: [
                              CupertinoListTile(
                                title: Text(
                                  'Vibration strength',
                                  style: AppTextStyles.body(),
                                ),
                                subtitle: SizedBox(
                                  width: double.infinity,
                                  child: CupertinoSlider(
                                    value: n.vibrationStrength,
                                    activeColor: AppColors.lime,
                                    onChanged: (v) => notifier.updateNotifications(
                                      n.copyWith(vibrationStrength: v),
                                    ),
                                  ),
                                ),
                              ),
                              CupertinoListTile(
                                title: Text(
                                  'Do Not Disturb',
                                  style: AppTextStyles.body(),
                                ),
                                trailing: CupertinoSwitch(
                                  value: n.dndEnabled,
                                  activeTrackColor: AppColors.lime,
                                  onChanged: (v) {
                                    HapticFeedback.lightImpact();
                                    notifier.updateNotifications(
                                      n.copyWith(dndEnabled: v),
                                    );
                                  },
                                ),
                              ),
                              CupertinoListTile(
                                title: Text(
                                  'Start Time',
                                  style: AppTextStyles.body(),
                                ),
                                trailing: Text(
                                  _formatTime(n.dndStartHour, n.dndStartMinute),
                                  style: AppTextStyles.body(AppColors.lime),
                                ),
                                onTap: () => _pickTime(
                                  context,
                                  hour: n.dndStartHour,
                                  minute: n.dndStartMinute,
                                  onSelected: (h, m) => notifier.updateNotifications(
                                    n.copyWith(
                                      dndStartHour: h,
                                      dndStartMinute: m,
                                    ),
                                  ),
                                ),
                              ),
                              CupertinoListTile(
                                title: Text(
                                  'End Time',
                                  style: AppTextStyles.body(),
                                ),
                                trailing: Text(
                                  _formatTime(n.dndEndHour, n.dndEndMinute),
                                  style: AppTextStyles.body(AppColors.lime),
                                ),
                                onTap: () => _pickTime(
                                  context,
                                  hour: n.dndEndHour,
                                  minute: n.dndEndMinute,
                                  onSelected: (h, m) => notifier.updateNotifications(
                                    n.copyWith(
                                      dndEndHour: h,
                                      dndEndMinute: m,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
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

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      leading: Icon(icon, size: 18, color: AppColors.textPrimary),
      title: Text(title, style: AppTextStyles.body()),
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
