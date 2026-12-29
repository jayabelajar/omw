import 'dart:async';

import '../device/direct_watch_screen.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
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
  final devices = <BluetoothDevice, String>{};
  StreamSubscription<List<ScanResult>>? results;
  bool busy = false;
  String status = 'Scan for your OLIKE META S1 Lite nearby.';

  bool matchesWatch(String name) => name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]'), '')
      .contains('metas1lite');

  final addressInput = TextEditingController();
  String? remembered;

  @override
  void initState() {
    super.initState();
    loadRemembered();
  }

  Future<void> loadRemembered() async {
    try {
      final address = await const MethodChannel('omw/watch')
          .invokeMethod<String>('saved');
      if (mounted) setState(() => remembered = address);
    } on MissingPluginException {
      // Some hosts only provide the demo.
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() => status = e.message ?? 'Gagal membaca perangkat.');
      }
    }
  }

  Future<void> openAddress(String address) async {
    final normalized = address.trim().toUpperCase();
    if (!RegExp(r'^(?:[0-9A-F]{2}:){5}[0-9A-F]{2}$').hasMatch(normalized)) {
      setState(() => status = 'Isi alamat BLE dalam format AA:BB:CC:DD:EE:FF.');
      return;
    }
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => DirectWatchScreen(address: normalized),
      ),
    );
    if (mounted) await loadRemembered();
  }

  Future<void> scan() async {
    setState(() {
      devices.clear();
      busy = true;
      status = 'Searching for nearby Bluetooth devices…';
    });
    try {
      await results?.cancel();
      results = FlutterBluePlus.onScanResults.listen(
        (batch) {
          if (!mounted) return;
          setState(() {
            for (final result in batch) {
              final name = result.advertisementData.advName;
              if (!matchesWatch(name) &&
                  !matchesWatch(result.device.platformName)) {
                continue;
              }
              devices[result.device] = name.isEmpty
                  ? result.device.platformName
                  : name;
            }
          });
        },
        onError: (Object error) {
          if (mounted) setState(() => status = 'Scan failed: $error');
        },
      );
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      for (final device in await FlutterBluePlus.systemDevices([])) {
        if (matchesWatch(device.platformName)) {
          devices.putIfAbsent(device, () => device.platformName);
        }
      }
      await FlutterBluePlus.isScanning.where((active) => !active).first;
      if (mounted && !status.startsWith('Scan failed')) {
        setState(
          () => status = devices.isEmpty
              ? 'No devices found. Wake your watch and scan again.'
              : 'Choose your watch.',
        );
      }
    } catch (error) {
      if (mounted) setState(() => status = 'Scan failed: $error');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    addressInput.dispose();
    results?.cancel();
    if (FlutterBluePlus.isScanningNow) unawaited(FlutterBluePlus.stopScan());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.bg,
      navigationBar: CupertinoNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => context.go('/splash'),
          child: const Icon(CupertinoIcons.back),
        ),
        middle: const Text('OhMyWatch'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            Text('Pair Your Watch', style: AppTextStyles.hero()),
            const SizedBox(height: 12),
            Text(status, style: AppTextStyles.body()),
            const SizedBox(height: 20),
            if (remembered != null)
              CupertinoButton(
                onPressed: busy ? null : () => openAddress(remembered!),
                child: const Text('Buka jam tersimpan'),
              ),
            if (busy) const CupertinoActivityIndicator(),
            ...[
              PrimaryButton(
                label: 'Scan for watches',
                onPressed: busy ? null : scan,
              ),
              for (final entry in devices.entries)
                AppCard(
                  title: entry.value.isEmpty ? 'Bluetooth device' : entry.value,
                  onTap: busy
                      ? null
                      : () => openAddress(entry.key.remoteId.str),
                  child: Text(entry.key.remoteId.str),
                ),
            ],
            const SizedBox(height: 16),
            AppCard(
              title: 'Alamat BLE jam',
              child: Column(
                children: [
                  const Text(
                    'Gunakan alamat data dari menu informasi jam. Alamat Bluetooth panggilan dapat berbeda.',
                  ),
                  CupertinoTextField(
                    controller: addressInput,
                    placeholder: 'AA:BB:CC:DD:EE:FF',
                    autocorrect: false,
                  ),
                  CupertinoButton(
                    onPressed: busy
                        ? null
                        : () => openAddress(addressInput.text),
                    child: const Text('Gunakan alamat'),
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
