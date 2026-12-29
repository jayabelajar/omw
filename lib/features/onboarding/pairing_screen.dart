import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});
  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  static const watch = MethodChannel('omw/watch');
  final nearby = <String, String>{};
  String? saved;
  String? error;
  bool searching = false;
  bool leaving = false;

  @override
  void initState() {
    super.initState();
    scan();
  }

  Future<void> scan() async {
    if (searching) return;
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
      navigationBar: CupertinoNavigationBar(
        middle: const Text('OhMyWatch'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => context.go('/splash?menu=1'),
          child: const Icon(CupertinoIcons.back),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            Text('Pilih perangkat', style: AppTextStyles.hero()),
            const SizedBox(height: 8),
            Text(
              error ??
                  (searching
                      ? 'Mencari jam di sekitar…'
                      : choices.isEmpty
                      ? 'Belum menemukan jam. Nyalakan layar jam dan dekatkan ke ponsel.'
                      : 'Pilih jam untuk membuka dashboard.'),
              style: AppTextStyles.body(),
            ),
            const SizedBox(height: 16),
            if (searching) const CupertinoActivityIndicator(),
            for (final device in choices.entries)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AppCard(
                  title: device.value,
                  icon: CupertinoIcons.clock,
                  showArrow: true,
                  onTap: () => select(device.key, device.value),
                  child: Text(
                    device.key == saved
                        ? (nearby.containsKey(saved)
                              ? 'Tersimpan · Terdeteksi sekarang'
                              : 'Jam tersimpan')
                        : 'Terdeteksi sekarang',
                  ),
                ),
              ),
            const SizedBox(height: 16),
            SecondaryButton(
              label: 'Pindai ulang',
              onPressed: searching ? null : scan,
            ),
          ],
        ),
      ),
    );
  }
}
