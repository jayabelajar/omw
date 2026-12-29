import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';
import '../../widgets/indicators.dart';

class DeviceStatusScreen extends ConsumerWidget {
  const DeviceStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final notifier = ref.read(watchControllerProvider.notifier);

    final spots = [
      for (var i = 0; i < watch.batteryHistory24h.length; i++)
        FlSpot(i.toDouble(), watch.batteryHistory24h[i]),
    ];

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PageHeader(title: 'Device Status'),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '${watch.batteryPercent}%',
                                        style: AppTextStyles.hero(),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'battery',
                                        style: AppTextStyles.body(
                                          AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${watch.deviceName} • ${watch.model}',
                                    style: AppTextStyles.caption(),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: AppSpacing.iconButtonSize,
                              height: AppSpacing.iconButtonSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.bg.withValues(alpha: 0.5),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(
                                CupertinoIcons.bolt_fill,
                                size: AppSpacing.iconSize,
                                color: AppColors.lime,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: MiniStatBar(
                                label: 'Battery',
                                progress: watch.batteryPercent / 100,
                                color: watch.isLowBattery
                                    ? AppColors.coral
                                    : AppColors.lime,
                                valueText: '${watch.batteryPercent}%',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: MiniStatBar(
                                label: 'Storage',
                                progress: watch.storage.usedRatio,
                                color: AppColors.blue,
                                valueText:
                                    '${watch.storage.usedGb.toStringAsFixed(0)}GB',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: MiniStatBar(
                                label: 'Memory',
                                progress: watch.memoryPercent,
                                color: AppColors.green,
                                valueText:
                                    '${(watch.memoryPercent * 100).round()}%',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: MiniStatBar(
                                label: 'Signal',
                                progress: watch.signalPercent,
                                color: AppColors.yellow,
                                valueText:
                                    '${(watch.signalPercent * 100).round()}%',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  AppCard(
                    icon: CupertinoIcons.bolt_fill,
                    title: '24-Hour Battery',
                    subtitle: 'About 2 days left',
                    child: SizedBox(
                      height: 170,
                      child: LineChart(
                        LineChartData(
                          minY: 50,
                          maxY: 105,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 15,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: AppColors.border,
                              strokeWidth: 1,
                              dashArray: const [4, 4],
                            ),
                          ),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 34,
                                interval: 20,
                                getTitlesWidget: (v, _) => Text(
                                  '${v.toInt()}%',
                                  style: AppTextStyles.caption(),
                                ),
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: AppColors.lime,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                checkToShowDot: (spot, barData) =>
                                    spot.x == spots.last.x,
                                getDotPainter: (_, _, _, _) =>
                                    FlDotCirclePainter(
                                  radius: 5,
                                  color: AppColors.textPrimary,
                                  strokeWidth: 2,
                                  strokeColor: AppColors.lime,
                                ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.lime.withValues(alpha: 0.22),
                                    AppColors.lime.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  AppCard(
                    icon: CupertinoIcons.tray_full_fill,
                    title: 'Storage',
                    subtitle:
                        '${watch.storage.usedGb.toStringAsFixed(0)} of ${watch.storage.totalGb.toStringAsFixed(0)} GB used',
                    child: SegmentedStorageBar(storage: watch.storage),
                  ),
                  const SizedBox(height: 16),
                  SecondaryButton(
                    label: 'Restart Watch',
                    icon: CupertinoIcons.restart,
                    onPressed: watch.isConnected
                        ? () async {
                            final confirmed = await showConfirmSheet(
                              context,
                              title: 'Restart Orbit One?',
                              message:
                                  'Your watch will power cycle and reconnect automatically.',
                              confirmLabel: 'Restart Watch',
                            );
                            if (confirmed && context.mounted) {
                              await notifier.restartWatch();
                              if (context.mounted) {
                                AppToast.show(context, 'Orbit One restarted');
                              }
                            }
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
