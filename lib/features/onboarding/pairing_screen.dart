import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});
  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen>
    with SingleTickerProviderStateMixin {
  static const watch = MethodChannel('omw/watch');
  late final AnimationController _radarController;
  final nearby = <String, String>{};
  String? saved;
  String? error;
  bool searching = false;
  bool leaving = false;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) scan();
    });
  }

  Future<void> scan() async {
    if (searching) return;
    _radarController.repeat();
    setState(() {
      searching = true;
      error = null;
      nearby.clear();
    });
    try {
      final known = await watch.invokeMethod<String>('saved');
      if (!mounted || leaving) return;
      setState(() => saved = known);
      if (await watch.invokeMethod<bool>('bluetoothAccess') != true) {
        throw PlatformException(
          code: 'permissions',
          message: 'Izinkan akses perangkat terdekat untuk mencari jam.',
        );
      }
      if (!mounted || leaving) return;
      final results = await watch.invokeListMethod<dynamic>('scan') ?? [];
      if (!mounted || leaving) return;
      for (final item in results) {
        nearby[item['id'] as String] = item['name'] as String;
      }
    } on PlatformException catch (e) {
      error = e.message ?? 'Pemindaian gagal. Periksa Bluetooth.';
    } on MissingPluginException {
      error = 'Pemindaian tersedia pada aplikasi Android.';
    } finally {
      _radarController.stop();
      if (mounted) setState(() => searching = false);
    }
  }

  Future<void> select(String id, String name) async {
    if (leaving) return;
    leaving = true;
    if (searching) await watch.invokeMethod('stopScan');
    if (mounted) context.go('/watch', extra: {'id': id, 'name': name});
  }

  @override
  void dispose() {
    _radarController.dispose();
    if (searching && !leaving) {
      watch.invokeMethod<void>('stopScan').catchError((Object _) {});
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choices = {
      ?saved: 'OLIKE META S1 LITE',
      ...nearby,
    };
    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'OhMyWatch',
              onBack: () => context.go('/splash?menu=1'),
              trailing: CircleIconButton(
                icon: CupertinoIcons.refresh,
                semanticLabel: 'Scan ulang',
                onPressed: searching ? null : scan,
              ),
            ),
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
                  Text('Pilih perangkat', style: AppTextStyles.hero()),
                  const SizedBox(height: 6),
                  Text(
                    error ??
                        (searching
                            ? 'Mencari jam di sekitar…'
                            : choices.isEmpty
                            ? 'Belum menemukan jam. Nyalakan layar jam dan dekatkan ke ponsel.'
                            : 'Pilih jam untuk membuka dashboard.'),
                    style: AppTextStyles.body(
                      error != null ? AppColors.coral : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (searching) ...[
                    Center(
                      child: SizedBox(
                        width: 170,
                        height: 170,
                        child: AnimatedBuilder(
                          animation: _radarController,
                          builder: (context, _) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                for (final offset in [0.0, 0.33, 0.66])
                                  _RadarRing(
                                    progress:
                                        (_radarController.value + offset) % 1.0,
                                  ),
                                const AppLogo(size: 72),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Row(
                        children: [
                          const CupertinoActivityIndicator(
                            color: AppColors.lime,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Memindai Bluetooth LE...',
                                  style: AppTextStyles.body(),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Pastikan Bluetooth aktif dan jam berada di dekat ponsel.',
                                  style: AppTextStyles.caption(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  for (final device in choices.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                      child: AppCard(
                        title: device.value,
                        icon: CupertinoIcons.clock_fill,
                        showArrow: true,
                        onTap: () => select(device.key, device.value),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    device.key == saved &&
                                        !nearby.containsKey(saved)
                                    ? AppColors.yellow
                                    : AppColors.green,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                device.key == saved
                                    ? (nearby.containsKey(saved)
                                          ? 'Perangkat tersimpan • Terlihat di sekitar'
                                          : 'Perangkat terakhir tersimpan')
                                    : 'Siap dihubungkan',
                                style: AppTextStyles.caption(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!searching) ...[
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: 'Pindai ulang',
                      icon: CupertinoIcons.refresh,
                      onPressed: scan,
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

class _RadarRing extends StatelessWidget {
  const _RadarRing({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final size = 76 + (progress * 94);
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.45;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.lime.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}
