import 'package:fl_chart/fl_chart.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(watchControllerProvider).health;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PageHeader(title: 'Heart Rate & Health'),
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
                    icon: CupertinoIcons.heart_fill,
                    title: '${health.heartRateBpm} bpm',
                    subtitle: 'Avg 14d Resting • ${health.avgRestingBpm} bpm',
                    child: SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          minY: 40,
                          maxY: 100,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 20,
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
                                reservedSize: 30,
                                interval: 20,
                                getTitlesWidget: (v, _) => Text(
                                  '${v.toInt()}',
                                  style: AppTextStyles.caption(),
                                ),
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            for (var i = 0; i < health.heartRate14Days.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: health.heartRate14Days[i].toDouble(),
                                    width: 10,
                                    borderRadius: BorderRadius.circular(6),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppColors.coral,
                                        AppColors.coral.withValues(alpha: 0.35),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  Row(
                    children: [
                      Expanded(
                        child: SquareCard(
                          title: 'Steps',
                          icon: CupertinoIcons.flame_fill,
                          iconColor: AppColors.lime,
                          value: '${health.steps}',
                          caption: 'Goal 10,000 today',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.cardGap),
                      Expanded(
                        child: SquareCard(
                          title: 'Calories',
                          icon: CupertinoIcons.bolt_fill,
                          iconColor: AppColors.yellow,
                          value: '${health.calories} kcal',
                          caption: 'Active energy',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  Row(
                    children: [
                      Expanded(
                        child: SquareCard(
                          title: 'Sleep',
                          icon: CupertinoIcons.moon_stars_fill,
                          iconColor: AppColors.blue,
                          value: health.sleepDuration,
                          caption: 'Restorative duration',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.cardGap),
                      Expanded(
                        child: SquareCard(
                          title: 'Blood Oxygen',
                          icon: CupertinoIcons.drop_fill,
                          iconColor: AppColors.coral,
                          value: '${health.bloodOxygen}%',
                          caption: 'Pulse range ${health.pulseRange}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          CupertinoIcons.info_circle,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Data is informational, not medical advice.',
                            style: AppTextStyles.caption(),
                          ),
                        ),
                      ],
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
