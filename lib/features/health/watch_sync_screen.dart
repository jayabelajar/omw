import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

class WatchSyncScreen extends StatefulWidget {
  const WatchSyncScreen({super.key});

  @override
  State<WatchSyncScreen> createState() => _WatchSyncScreenState();
}

class _WatchSyncScreenState extends State<WatchSyncScreen> {
  static const health = MethodChannel('omw/health');
  Map<String, dynamic> values = {};
  bool busy = false;
  String? error;
  DateTime? checked;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh({bool permissions = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (permissions) await health.invokeMethod<void>('permissions');
      final data = await health.invokeMapMethod<String, dynamic>('read');
      if (mounted) {
        setState(() {
          values = data ?? {};
          checked = DateTime.now();
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() {
          values = {};
          checked = null;
          error = e.message;
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openFitCloud() async {
    try {
      final opened = await const MethodChannel('omw/companion')
          .invokeMethod<bool>('open');
      if (opened != true && mounted) {
        setState(() => error = 'Pasang FitCloudPro untuk menyinkronkan jam.');
      }
    } on PlatformException catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final granted = values['granted'] as List? ?? [];
    final labels = {
      'steps': 'Langkah',
      'sleep': 'Tidur',
      'heart': 'Detak jantung rata-rata',
    };
    String display(String key) {
      if (!granted.contains(key)) return 'Izin belum diberikan';
      final value = values[key] as int?;
      if (value == null) return 'Belum ada data';
      if (key == 'heart') return '$value bpm';
      if (key == 'sleep') {
        final d = Duration(milliseconds: value);
        return '${d.inHours} jam ${d.inMinutes.remainder(60)} menit';
      }
      return '$value langkah';
    }

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Sinkronisasi jam'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Aktivitas hari ini', style: AppTextStyles.hero()),
            const SizedBox(height: 12),
            const Text(
              'Sambungkan META S1 Lite di FitCloudPro, aktifkan berbagi ke Health Connect, lalu perbarui ringkasan di sini.',
            ),
            CupertinoButton(
              onPressed: openFitCloud,
              child: const Text('Buka FitCloudPro'),
            ),
            for (final entry in labels.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  title: entry.value,
                  child: Text(display(entry.key)),
                ),
              ),
            if (error != null) Text(error!),
            if (checked != null)
              Text(
                'Health Connect diperiksa pukul ${checked!.hour.toString().padLeft(2, '0')}:${checked!.minute.toString().padLeft(2, '0')}',
              ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Perbarui ringkasan',
              onPressed: busy ? null : refresh,
            ),
            if (granted.length < labels.length)
              CupertinoButton(
                onPressed: busy ? null : () => refresh(permissions: true),
                child: const Text('Atur izin baca'),
              ),
          ],
        ),
      ),
    );
  }
}
