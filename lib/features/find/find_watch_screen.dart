import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/mock_watch_service.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';
import '../../widgets/feedback.dart';

class FindWatchScreen extends ConsumerWidget {
  const FindWatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(watchControllerProvider);
    final notifier = ref.read(watchControllerProvider.notifier);

    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PageHeader(title: 'Find Watch'),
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                    child: Container(
                      height: 220,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.cardRadius,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _StylizedMapPainter(
                                pulseColor: watch.playingSound
                                    ? AppColors.lime
                                    : AppColors.blue,
                              ),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: watch.lostMode
                                        ? AppColors.pink
                                        : AppColors.lime,
                                    boxShadow: [
                                      BoxShadow(
                                        color: (watch.lostMode
                                                ? AppColors.pink
                                                : AppColors.lime)
                                            .withValues(alpha: 0.45),
                                        blurRadius: 18,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.location_solid,
                                    color: AppColors.bg,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bg.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Demo Watch • ${watch.distanceMeters} m away',
                                    style: AppTextStyles.caption(
                                      AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                  AppCard(
                    icon: CupertinoIcons.map_pin_ellipse,
                    title: watch.lastKnownLocation,
                    subtitle: watch.lostMode
                        ? 'Lost Mode active • Watch locked with contact note'
                        : 'Last pinged ${watch.lastSyncedText.toLowerCase()}',
                    child: Column(
                      children: [
                        PrimaryButton(
                          label: watch.playingSound ? 'Stop Sound' : 'Play Sound',
                          icon: watch.playingSound
                              ? CupertinoIcons.stop_fill
                              : CupertinoIcons.speaker_2_fill,
                          onPressed: watch.isConnected
                              ? () => notifier.togglePlaySound()
                              : null,
                        ),
                        const SizedBox(height: 10),
                        DangerButton(
                          label: watch.lostMode
                              ? 'Disable Lost Mode'
                              : 'Enable Lost Mode',
                          icon: CupertinoIcons.lock_shield_fill,
                          onPressed: () async {
                            if (watch.lostMode) {
                              await notifier.toggleLostMode(false);
                              if (context.mounted) {
                                AppToast.show(context, 'Lost Mode disabled');
                              }
                              return;
                            }
                            final ok = await showConfirmSheet(
                              context,
                              title: 'Enable Lost Mode?',
                              message:
                                  'Locks Demo Watch with your PIN and displays a recovery message on screen.',
                              confirmLabel: 'Enable Lost Mode',
                              isDestructive: true,
                            );
                            if (ok) {
                              await notifier.toggleLostMode(true);
                              if (context.mounted) {
                                AppToast.show(context, 'Lost Mode enabled');
                              }
                            }
                          },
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

class _StylizedMapPainter extends CustomPainter {
  _StylizedMapPainter({required this.pulseColor});

  final Color pulseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var x = 24.0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 24.0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final roadPaint = Paint()
      ..color = AppColors.track
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width, size.height * 0.72),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.25, 0),
      Offset(size.width * 0.68, size.height),
      roadPaint,
    );

    final center = size.center(Offset.zero);
    for (final r in [44.0, 76.0]) {
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = pulseColor.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_StylizedMapPainter oldDelegate) =>
      oldDelegate.pulseColor != pulseColor;
}
