import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/models.dart';

class WatchPreview extends StatelessWidget {
  const WatchPreview({
    super.key,
    required this.face,
    this.size = 110,
    this.showComplications = true,
    this.centerLabel,
  });

  final WatchFaceConfig face;
  final double size;
  final String? centerLabel;
  final bool showComplications;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0A0D11),
          border: Border.all(
            color: const Color(0xFF3A414B),
            width: math.max(2.0, size * 0.045),
          ),
          boxShadow: [
            BoxShadow(
              color: face.accentColor.withValues(alpha: 0.16),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipOval(
          child: CustomPaint(
            painter: _WatchFacePainter(
              face: face,
              showComplications: showComplications,
            ),
            child: Center(
              child: _buildCenterTime(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterTime() {
    if (face.category == WatchFaceCategory.analog) {
      return const SizedBox.shrink();
    }
    final isLarge = size >= 90;
    final fontSize = isLarge ? size * 0.22 : size * 0.24;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          centerLabel ?? '10:09',
          style: AppTextStyles.title(AppColors.textPrimary).copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: face.category == WatchFaceCategory.sport ? 1.2 : 0,
            height: 1.0,
          ),
        ),
        if (centerLabel == null && isLarge && face.category != WatchFaceCategory.minimal) ...[
          const SizedBox(height: 3),
          Text(
            'TUE 29',
            style: AppTextStyles.caption(face.accentColor).copyWith(
              fontSize: size * 0.085,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _WatchFacePainter extends CustomPainter {
  _WatchFacePainter({
    required this.face,
    required this.showComplications,
  });

  final WatchFaceConfig face;
  final bool showComplications;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    // Subtle radial face backdrop
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          face.accentColor.withValues(alpha: 0.14),
          const Color(0xFF0A0D11),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Dial style markings
    if (face.dialStyle == WatchDialStyle.ticks) {
      final tickPaint = Paint()
        ..color = AppColors.textSecondary.withValues(alpha: 0.55)
        ..strokeWidth = size.shortestSide < 70 ? 1.0 : 1.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 12; i++) {
        final angle = (i * 30) * math.pi / 180;
        final outer = center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.88);
        final inner = center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.78);
        canvas.drawLine(inner, outer, tickPaint);
      }
    } else if (face.dialStyle == WatchDialStyle.rings) {
      final ringPaint = Paint()
        ..color = face.accentColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide < 70 ? 1.5 : 2.5;
      canvas.drawCircle(center, radius * 0.82, ringPaint);
    }

    // Analog hands
    if (face.category == WatchFaceCategory.analog) {
      final hourPaint = Paint()
        ..color = AppColors.textPrimary
        ..strokeWidth = size.shortestSide < 70 ? 2.0 : 3.0
        ..strokeCap = StrokeCap.round;
      final minutePaint = Paint()
        ..color = face.accentColor
        ..strokeWidth = size.shortestSide < 70 ? 1.5 : 2.2
        ..strokeCap = StrokeCap.round;

      final hourAngle = -140 * math.pi / 180;
      final minAngle = -35 * math.pi / 180;

      canvas.drawLine(
        center,
        center + Offset(math.cos(hourAngle), math.sin(hourAngle)) * (radius * 0.44),
        hourPaint,
      );
      canvas.drawLine(
        center,
        center + Offset(math.cos(minAngle), math.sin(minAngle)) * (radius * 0.66),
        minutePaint,
      );
      canvas.drawCircle(center, size.shortestSide * 0.04, Paint()..color = face.accentColor);
    }

    // Complication dots on larger previews
    if (showComplications && size.shortestSide >= 90) {
      final slots = <Offset, WatchComplication>{
        Offset(center.dx, center.dy - radius * 0.52): face.topComplication,
        Offset(center.dx + radius * 0.52, center.dy): face.rightComplication,
        Offset(center.dx, center.dy + radius * 0.52): face.bottomComplication,
        Offset(center.dx - radius * 0.52, center.dy): face.leftComplication,
      };
      for (final entry in slots.entries) {
        if (entry.value == WatchComplication.none) continue;
        final dotPaint = Paint()
          ..color = face.accentColor.withValues(alpha: 0.28);
        canvas.drawCircle(entry.key, radius * 0.13, dotPaint);
        final borderPaint = Paint()
          ..color = face.accentColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
        canvas.drawCircle(entry.key, radius * 0.13, borderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_WatchFacePainter oldDelegate) {
    return oldDelegate.face != face ||
        oldDelegate.showComplications != showComplications;
  }
}
