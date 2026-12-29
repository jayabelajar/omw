import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../data/models.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/indicators.dart';

class SoftwareUpdateScreen extends ConsumerWidget {
  const SoftwareUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final update = watch.update;
    final notifier = ref.read(watchControllerProvider.notifier);

    final batteryTooLow = watch.batteryPercent < 50;
    final isRunning = update.stage == UpdateStage.downloading ||
        update.stage == UpdateStage.installing ||
        update.stage == UpdateStage.restarting;
    final isFailed = update.stage == UpdateStage.failed;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PageHeader(title: 'Software Update'),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  4,
                  AppSpacing.screenPadding,
                  32,
                ),
                children: [
                  AppCard(
                    child: Column(
                      children: [
                        BatteryRing(
                          percent: isRunning
                              ? (update.progress * 100).round()
                              : watch.batteryPercent,
                          size: 132,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isRunning
                                    ? '${(update.progress * 100).round()}%'
                                    : update.available
                                        ? 'v${update.version}'
                                        : 'v${watch.firmware}',
                                style: AppTextStyles.title(),
                              ),
                              Text(
                                update.stage.label,
                                style: AppTextStyles.caption(
                                  isFailed
                                      ? AppColors.coral
                                      : AppColors.lime,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          update.available
                              ? 'Demo OS ${update.version}'
                              : 'Demo Watch is up to date',
                          style: AppTextStyles.title(),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          update.available
                              ? '${update.sizeMb} MB • Current: ${watch.firmware}'
                              : 'Firmware ${watch.firmware} installed',
                          style: AppTextStyles.caption(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  if (isFailed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                      child: AppCard(
                        borderColor: AppColors.coral.withValues(alpha: 0.5),
                        icon: CupertinoIcons.exclamationmark_triangle_fill,
                        title: 'Update Failed',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              update.errorMessage ??
                                  'Unable to complete software update.',
                              style: AppTextStyles.body(AppColors.coral),
                            ),
                            const SizedBox(height: 14),
                            PrimaryButton(
                              label: 'Try Again',
                              icon: CupertinoIcons.refresh,
                              onPressed: batteryTooLow
                                  ? null
                                  : () => notifier.startFirmwareUpdate(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (batteryTooLow && update.available)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                      child: AppCard(
                        borderColor: AppColors.yellow.withValues(alpha: 0.45),
                        icon: CupertinoIcons.battery_25,
                        title: 'Charge Watch to 50%',
                        child: Text(
                          'Demo Watch is at ${watch.batteryPercent}% battery. At least 50% charge is required so the watch does not power off mid-install.',
                          style: AppTextStyles.body(AppColors.yellow),
                        ),
                      ),
                    ),
                  AppCard(
                    icon: CupertinoIcons.doc_text_fill,
                    title: 'Release Notes',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final note in update.releaseNotes)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '•  ',
                                  style: AppTextStyles.body(AppColors.lime),
                                ),
                                Expanded(
                                  child: Text(note, style: AppTextStyles.body()),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (update.available && !isFailed) ...[
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: isRunning
                          ? '${update.stage.label}...'
                          : 'Download and Install',
                      loading: isRunning,
                      onPressed: (batteryTooLow || !watch.isConnected || isRunning)
                          ? null
                          : () => notifier.startFirmwareUpdate(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
