import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';
import '../../widgets/indicators.dart';
import '../../widgets/watch_preview.dart';

typedef LiveHomeDevice = ({
  String name,
  Uint8List? wallpaper,
  int? battery,
  int? steps,
  int? heart,
  String synced,
  bool finding,
  Future<void> Function() refresh,
  void Function() find,
  VoidCallback selectDevice,
  void Function(int index) faces,
  VoidCallback alarms,
  VoidCallback health,
  VoidCallback settings,
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.device});

  final LiveHomeDevice? device;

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
              state.isLowBattery
                  ? 'Restore Battery (78%)'
                  : 'Simulate Low Battery (14%)',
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
              state.forceEmptyApps
                  ? 'Restore Installed Apps'
                  : 'Simulate Empty App List',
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
    final live = device;
    final isConnected = live != null ? true : watch.isConnected;
    final disabled = !isConnected;
    final batteryPercent = live?.battery ?? watch.batteryPercent;
    final deviceName = live?.name ?? watch.deviceName;
    final syncedText = live?.synced ?? watch.lastSyncedText;
    final finding = live?.finding ?? watch.playingSound;
    final heartRateText = live != null
        ? '${live.heart ?? '--'} bpm'
        : '${watch.health.heartRateBpm} bpm';
    final stepsText = '${live?.steps ?? watch.health.steps}';

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: live != null ? live.refresh : () => notifier.syncNow(),
          ),
          SliverSafeArea(
            bottom: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                8,
                AppSpacing.screenPadding,
                114,
              ),
              sliver: SliverList.list(
                children: [
                  // 1. Logo (left, long-press for debug) + Responsive Title + Bell (right)
                  Row(
                    children: [
                      Semantics(
                        label: 'Orbit Watch logo, long press for debug menu',
                        child: GestureDetector(
                          onTap: live?.selectDevice,
                          onLongPress: () => _showDebugSheet(context, ref),
                          child: const AppLogo(size: 44),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              live != null ? 'OhMyWatch' : 'Orbit Watch',
                              style: AppTextStyles.cardTitle(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              isConnected ? 'Companion' : 'Disconnected',
                              style: AppTextStyles.caption(
                                isConnected ? AppColors.lime : AppColors.coral,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleIconButton(
                        icon: CupertinoIcons.bell_fill,
                        semanticLabel: 'Notifications',
                        onPressed: live != null
                            ? live.alarms
                            : () => context.push('/notifications'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (live == null)
                    GlobalStatusBanners(
                      isConnected: watch.isConnected,
                      isSyncing: watch.isSyncing,
                      syncProgress: watch.syncProgress,
                      isLowBattery: watch.isLowBattery,
                      batteryPercent: watch.batteryPercent,
                      onReconnect: notifier.reconnect,
                    ),

                  // 2. Hero card: BatteryRing around WatchPreview / live wallpaper
                  AppCard(
                    child: Row(
                      children: [
                        BatteryRing(
                          percent: batteryPercent,
                          size: 120,
                          strokeWidth: 7,
                          child: live?.wallpaper != null
                              ? ClipOval(
                                  child: Image.memory(
                                    live!.wallpaper!,
                                    width: 88,
                                    height: 88,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : WatchPreview(
                                  face: watch.activeFace,
                                  size: 88,
                                  showComplications: false,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                deviceName,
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
                                      color: isConnected
                                          ? AppColors.green
                                          : AppColors.coral,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      isConnected
                                          ? 'Connected • $batteryPercent%'
                                          : 'Disconnected',
                                      style: AppTextStyles.body(
                                        isConnected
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
                                syncedText,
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
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: SquareCard(
                                title: 'Find Watch',
                                icon: CupertinoIcons.location_fill,
                                iconColor: finding
                                    ? AppColors.bg
                                    : AppColors.textPrimary,
                                iconBgColor: finding ? AppColors.lime : null,
                                value: finding
                                    ? 'Ringing'
                                    : '${watch.distanceMeters} m',
                                caption: live != null
                                    ? (finding ? 'Tap to stop' : 'Tap to ring')
                                    : 'Last known nearby • Tap to locate',
                                onTap: live != null
                                    ? live.find
                                    : () => context.push('/find'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.cardGap),
                            Expanded(
                              child: SquareCard(
                                title: 'Silent Mode',
                                icon: watch.silentMode
                                    ? CupertinoIcons.bell_slash_fill
                                    : CupertinoIcons.bell_fill,
                                iconColor: watch.silentMode
                                    ? AppColors.bg
                                    : AppColors.textPrimary,
                                iconBgColor: watch.silentMode
                                    ? AppColors.lime
                                    : null,
                                accentBorder: watch.silentMode
                                    ? AppColors.lime.withValues(alpha: 0.45)
                                    : null,
                                value: watch.silentMode ? 'On' : 'Off',
                                caption: watch.silentMode
                                    ? 'Haptics muted • Tap to unmute'
                                    : 'Alerts active • Tap to mute',
                                onTap: () =>
                                    notifier.toggleSilentMode(!watch.silentMode),
                              ),
                            ),
                          ],
                        ),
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
                        onTap: live != null
                            ? () => live.faces(0)
                            : () => context.go('/faces'),
                        child: SizedBox(
                          height: 76,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: 5,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final face = watch.faces[index];
                              final active = face.id == watch.activeFaceId;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  if (live != null) {
                                    live.faces(index);
                                  } else {
                                    notifier.selectWatchFace(face.id);
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: active
                                        ? AppColors.lime.withValues(alpha: 0.16)
                                        : null,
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
                    subtitle:
                        '${watch.storage.usedGb.toStringAsFixed(0)} of ${watch.storage.totalGb.toStringAsFixed(0)} GB used',
                    showArrow: true,
                    onTap: live != null
                        ? live.settings
                        : () => context.push('/device'),
                    child: Row(
                      children: [
                        Expanded(
                          child: MiniStatBar(
                            label: 'Battery',
                            progress: batteryPercent / 100,
                            color: batteryPercent < 20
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
                    subtitle: 'Synced from $deviceName sensors',
                    showArrow: true,
                    onTap: live != null
                        ? live.health
                        : () => context.push('/health'),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Heart Rate', style: AppTextStyles.caption()),
                              const SizedBox(height: 2),
                              Text(
                                heartRateText,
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
                                stepsText,
                                style: AppTextStyles.title(AppColors.lime),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 7. Update banner when available
                  if (live == null && watch.update.available) ...[
                    const SizedBox(height: AppSpacing.cardGap),
                    AppCard(
                      icon: CupertinoIcons.arrow_down_circle_fill,
                      title: 'OrbitOS ${watch.update.version} Available',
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
