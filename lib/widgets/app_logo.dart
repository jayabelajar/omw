import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import '../core/tokens.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.lime, AppColors.blue],
        ),
        border: Border.all(
          color: CupertinoColors.white.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lime.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _OrbitLogoPainter(),
      ),
    );
  }
}

class _OrbitLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide * 0.28;

    final ringPaint = Paint()
      ..color = AppColors.bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.065
      ..strokeCap = StrokeCap.round;

    // Outer watch bezel arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -math.pi * 0.25,
      math.pi * 1.65,
      false,
      ringPaint,
    );

    // Watch hands
    final handPaint = Paint()
      ..color = AppColors.bg
      ..strokeWidth = size.shortestSide * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      center + Offset(0, -r * 0.52),
      handPaint,
    );
    canvas.drawLine(
      center,
      center + Offset(r * 0.45, r * 0.2),
      handPaint,
    );

    // Orbit dot
    canvas.drawCircle(
      center + Offset(r * 0.85, -r * 0.65),
      size.shortestSide * 0.06,
      Paint()..color = AppColors.bg,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
