import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';
import '../../widgets/indicators.dart';
import '../../widgets/watch_preview.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showDebugSheet(BuildContext context, WidgetRef ref) {
    HapticFeedback.mediumImpact();
    final notifier = ref.read(watchControllerProvider.notifier);
    final state = ref.read(watchControllerProvider);

    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Debug Global States'),
        message: const Text('Trigger simulated states for QA testing'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.debugToggleDisconnected();
            },
            child: Text(
              state.isConnected ? 'Simulate Disconnected' : 'Restore Connection',
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.debugTriggerSyncing();
            },
            child: const Text('Trigger Syncing'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.debugToggleLowBattery();
            },
            child: Text(
              state.isLowBattery ? 'Restore Battery (78%)' : 'Simulate Low Battery (14%)',
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.debugTriggerUpdateFailed();
              context.push('/update');
            },
            child: const Text('Simulate Update Failed'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.debugToggleEmptyApps();
            },
            child: Text(
              state.forceEmptyApps ? 'Restore Installed Apps' : 'Simulate Empty App List',
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Close'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final notifier = ref.read(watchControllerProvider.notifier);
    final disabled = !watch.isConnected;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: () => notifier.syncNow(),
          ),
          SliverSafeArea(
            bottom: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                8,
                AppSpacing.screenPadding,
                110,
              ),
              sliver: SliverList.list(
                children: [
                  // 1. Avatar (left, long-press for debug) + Notification bell (right)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Semantics(
                        label: 'User profile, long press for debug menu',
                        child: GestureDetector(
                          onLongPress: () => _showDebugSheet(context, ref),
                          child: Container(
                            width: AppSpacing.iconButtonSize,
                            height: AppSpacing.iconButtonSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.lime, AppColors.blue],
                              ),
                              border: Border.all(
                                color: AppColors.textPrimary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'OMW',
                                style: AppTextStyles.body(AppColors.bg).copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Flexible(child: Text('OMW Demo', style: AppTextStyles.cardTitle(), textAlign: TextAlign.center)),
                      CircleIconButton(
                        icon: CupertinoIcons.bell_fill,
                        semanticLabel: 'Notifications',
                        onPressed: () => context.push('/notifications'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  GlobalStatusBanners(
                    isConnected: watch.isConnected,
                    isSyncing: watch.isSyncing,
                    syncProgress: watch.syncProgress,
                    isLowBattery: watch.isLowBattery,
                    batteryPercent: watch.batteryPercent,
                    onReconnect: notifier.reconnect,
                  ),

                  // 2. Hero card: BatteryRing around WatchPreview
                  AppCard(
                    child: Row(
                      children: [
                        BatteryRing(
                          percent: watch.batteryPercent,
                          size: 122,
                          strokeWidth: 7,
                          child: WatchPreview(
                            face: watch.activeFace,
                            size: 92,
                            showComplications: false,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                watch.deviceName,
                                style: AppTextStyles.title(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: watch.isConnected
                                          ? AppColors.green
                                          : AppColors.coral,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      watch.isConnected
                                          ? 'Connected • ${watch.batteryPercent}%'
                                          : 'Disconnected',
                                      style: AppTextStyles.body(
                                        watch.isConnected
                                            ? AppColors.green
                                            : AppColors.coral,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                watch.lastSyncedText,
                                style: AppTextStyles.caption(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  // 3. Two SquareCards: Find Watch, Silent Mode
                  IgnorePointer(
                    ignoring: disabled,
                    child: Opacity(
                      opacity: disabled ? 0.5 : 1.0,
                      child: Row(
                        children: [
                          Expanded(
                            child: SquareCard(
                              title: 'Find Watch',
                              icon: CupertinoIcons.location_fill,
                              iconColor: watch.playingSound
                                  ? AppColors.lime
                                  : AppColors.textPrimary,
                              value: watch.playingSound ? 'Ringing' : '${watch.distanceMeters} m away',
                              caption: 'Tap to locate',
                              onTap: () => context.push('/find'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.cardGap),
                          Expanded(
                            child: SquareCard(
                              title: 'Silent Mode',
                              icon: CupertinoIcons.bell_slash_fill,
                              value: watch.silentMode ? 'On' : 'Off',
                              caption: watch.silentMode
                                  ? 'Haptics muted'
                                  : 'Alerts active',
                              trailing: CupertinoSwitch(
                                value: watch.silentMode,
                                activeTrackColor: AppColors.lime,
                                onChanged: (v) {
                                  HapticFeedback.lightImpact();
                                  notifier.toggleSilentMode(v);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  // 4. Watch Faces card: 5 round previews, active has lime border
                  IgnorePointer(
                    ignoring: disabled,
                    child: Opacity(
                      opacity: disabled ? 0.5 : 1.0,
                      child: AppCard(
                        icon: CupertinoIcons.clock_fill,
                        title: 'Watch Faces',
                        subtitle: 'Active: ${watch.activeFace.name}',
                        showArrow: true,
                        onTap: () => context.go('/faces'),
                        child: SizedBox(
                          height: 76,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: 5,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final face = watch.faces[index];
                              final active = face.id == watch.activeFaceId;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  notifier.selectWatchFace(face.id);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: active
                                          ? AppColors.lime
                                          : AppColors.border,
                                      width: active ? 2 : 1,
                                    ),
                                  ),
                                  child: WatchPreview(
                                    face: face,
                                    size: 62,
                                    showComplications: false,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  // 5. Device Status card: 4 MiniStatBars
                  AppCard(
                    icon: CupertinoIcons.gauge,
                    title: 'Device Status',
                    subtitle: '${watch.storage.usedGb.toStringAsFixed(0)} of ${watch.storage.totalGb.toStringAsFixed(0)} GB used',
                    showArrow: true,
                    onTap: () => context.push('/device'),
                    child: Row(
                      children: [
                        Expanded(
                          child: MiniStatBar(
                            label: 'Battery',
                            progress: watch.batteryPercent / 100,
                            color: watch.isLowBattery
                                ? AppColors.coral
                                : AppColors.lime,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MiniStatBar(
                            label: 'Storage',
                            progress: watch.storage.usedRatio,
                            color: AppColors.blue,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MiniStatBar(
                            label: 'Memory',
                            progress: watch.memoryPercent,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MiniStatBar(
                            label: 'Signal',
                            progress: watch.signalPercent,
                            color: AppColors.yellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),

                  // 6. Health Today card
                  AppCard(
                    icon: CupertinoIcons.heart_fill,
                    title: 'Health Today',
                    subtitle: 'Synced from Demo Watch sensors',
                    showArrow: true,
                    onTap: () => context.push('/health'),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Heart Rate', style: AppTextStyles.caption()),
                              const SizedBox(height: 2),
                              Text(
                                '${watch.health.heartRateBpm} bpm',
                                style: AppTextStyles.title(AppColors.coral),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Steps', style: AppTextStyles.caption()),
                              const SizedBox(height: 2),
                              Text(
                                '${watch.health.steps}',
                                style: AppTextStyles.title(AppColors.lime),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 7. Update banner when available
                  if (watch.update.available) ...[
                    const SizedBox(height: AppSpacing.cardGap),
                    AppCard(
                      icon: CupertinoIcons.arrow_down_circle_fill,
                      title: 'Demo OS ${watch.update.version} Available',
                      subtitle: '${watch.update.sizeMb} MB • Ready to install',
                      borderColor: AppColors.lime.withValues(alpha: 0.4),
                      showArrow: true,
                      onTap: () => context.push('/update'),
                      child: Text(
                        'Tap to review release notes and update your watch.',
                        style: AppTextStyles.caption(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

