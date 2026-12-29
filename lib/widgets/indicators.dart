import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/models.dart';

class BatteryRing extends StatelessWidget {
  const BatteryRing({
    super.key,
    required this.percent,
    this.size = 136,
    this.strokeWidth = 8,
    this.child,
  });

  final int percent;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final target = (percent / 100).clamp(0.0, 1.0);
    final ringColor = percent < 20 ? AppColors.coral : AppColors.lime;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: AppMotion.ringAnimation,
      curve: AppMotion.easeOut,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _BatteryRingPainter(
              progress: value,
              strokeWidth: strokeWidth,
              activeColor: ringColor,
            ),
            child: Center(
              child: child ??
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percent%',
                        style: AppTextStyles.title(),
                      ),
                      Text(
                        'Battery',
                        style: AppTextStyles.caption(),
                      ),
                    ],
                  ),
            ),
          ),
        );
      },
    );
  }
}

class _BatteryRingPainter extends CustomPainter {
  _BatteryRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.activeColor,
  });

  final double progress;
  final double strokeWidth;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = AppColors.track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (progress <= 0) return;

    final sweep = math.pi * 2 * progress;
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: -math.pi / 2 + math.pi * 2,
        colors: [
          activeColor,
          AppColors.green,
          AppColors.blue,
          activeColor,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, activePaint);
  }

  @override
  bool shouldRepaint(_BatteryRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}

class MiniStatBar extends StatelessWidget {
  const MiniStatBar({
    super.key,
    required this.label,
    required this.progress,
    required this.color,
    this.valueText,
  });

  final String label;
  final double progress;
  final Color color;
  final String? valueText;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.caption(AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (valueText != null) ...[
              const SizedBox(width: 4),
              Text(
                valueText!,
                style: AppTextStyles.caption(AppColors.textPrimary),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
          child: SizedBox(
            height: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: AppColors.track),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: clamped,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.pillRadius,
                      ),
                    ),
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

class SegmentedStorageBar extends StatelessWidget {
  const SegmentedStorageBar({
    super.key,
    required this.storage,
  });

  final StorageBreakdown storage;

  @override
  Widget build(BuildContext context) {
    final total = storage.totalGb;
    final appsFlex = ((storage.appsGb / total) * 1000).round().clamp(1, 1000);
    final musicFlex = ((storage.musicGb / total) * 1000).round().clamp(1, 1000);
    final photosFlex = ((storage.photosGb / total) * 1000).round().clamp(1, 1000);
    final systemFlex = ((storage.systemGb / total) * 1000).round().clamp(1, 1000);
    final freeGb = (total - storage.usedGb).clamp(0.0, total);
    final freeFlex = ((freeGb / total) * 1000).round().clamp(1, 1000);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                Expanded(flex: appsFlex, child: Container(color: AppColors.lime)),
                const SizedBox(width: 2),
                Expanded(flex: musicFlex, child: Container(color: AppColors.blue)),
                const SizedBox(width: 2),
                Expanded(
                  flex: photosFlex,
                  child: Container(color: AppColors.coral),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: systemFlex,
                  child: Container(color: AppColors.yellow),
                ),
                const SizedBox(width: 2),
                Expanded(flex: freeFlex, child: Container(color: AppColors.track)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          children: [
            _LegendDot(
              color: AppColors.lime,
              label: 'Apps ${storage.appsGb.toStringAsFixed(1)} GB',
            ),
            _LegendDot(
              color: AppColors.blue,
              label: 'Music ${storage.musicGb.toStringAsFixed(1)} GB',
            ),
            _LegendDot(
              color: AppColors.coral,
              label: 'Photos ${storage.photosGb.toStringAsFixed(1)} GB',
            ),
            _LegendDot(
              color: AppColors.yellow,
              label: 'System ${storage.systemGb.toStringAsFixed(1)} GB',
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.caption()),
      ],
    );
  }
}
