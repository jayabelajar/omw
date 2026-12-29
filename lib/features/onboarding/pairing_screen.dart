import 'dart:async';
import 'dart:convert';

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
  final readings = <String, String>{};
  StreamSubscription<List<ScanResult>>? results;
  StreamSubscription<BluetoothConnectionState>? connection;
  BluetoothDevice? selected;
  bool busy = false;
  String status = 'Scan for your OLIKE META S1 Lite nearby.';

  bool matchesWatch(String name) => name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]'), '')
      .contains('metas1lite');

  Future<void> openCompanion() async {
    try {
      final opened = await const MethodChannel('omw/companion')
          .invokeMethod<bool>('open');
      if (mounted && opened != true) {
        setState(
          () => status = 'Install FitCloudPro to use companion features.',
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() => status = error.message ?? 'Could not open FitCloudPro.');
      }
    }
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
      for (final device in [
        ...await FlutterBluePlus.systemDevices([]),
        ...await FlutterBluePlus.bondedDevices,
      ]) {
        if (!matchesWatch(device.platformName)) continue;
        devices.putIfAbsent(device, () => device.platformName);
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

  Future<void> connect(BluetoothDevice device) async {
    setState(() {
      selected = device;
      busy = true;
      status = 'Connecting…';
      readings.clear();
    });
    try {
      await device.connect(timeout: const Duration(seconds: 15));
      if (!mounted) {
        await device.disconnect();
        return;
      }
      connection = device.connectionState.listen((state) {
        if (mounted && state == BluetoothConnectionState.disconnected) {
          setState(() {
            selected = null;
            readings.clear();
            status = 'Watch disconnected.';
          });
        }
      });
      final services = await device.discoverServices();
      final values = <String, String>{};
      for (final service in services) {
        for (final characteristic in service.characteristics) {
          if (!characteristic.properties.read) continue;
          final battery =
              service.uuid == Guid('180f') &&
              characteristic.uuid == Guid('2a19');
          final firmware =
              service.uuid == Guid('180a') &&
              characteristic.uuid == Guid('2a26');
          if (!battery && !firmware) continue;
          try {
            final bytes = await characteristic.read();
            if (battery && bytes.length == 1 && bytes.first <= 100) {
              values['Battery'] = '${bytes.first}%';
            }
            if (firmware && bytes.isNotEmpty) {
              values['Firmware'] = utf8.decode(bytes);
            }
          } catch (_) {
            // Some watches require vendor authorization for optional reads.
          }
        }
      }
      if (mounted && selected == device && device.isConnected) {
        setState(() {
          readings.addAll(values);
          status = values.isEmpty
              ? 'Connected. Battery and firmware readings are unavailable.'
              : 'Connected';
        });
      }
    } catch (error) {
      await connection?.cancel();
      await device.disconnect();
      if (mounted) {
        setState(() {
          selected = null;
          status = 'Connection failed: $error';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    results?.cancel();
    connection?.cancel();
    if (FlutterBluePlus.isScanningNow) unawaited(FlutterBluePlus.stopScan());
    selected?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watch = selected;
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
            CupertinoButton(
              onPressed: busy ? null : openCompanion,
              child: const Text('Watch faces & health in FitCloudPro'),
            ),
            const SizedBox(height: 20),
            if (busy) const CupertinoActivityIndicator(),
            if (watch == null) ...[
              PrimaryButton(
                label: 'Scan for watches',
                onPressed: busy ? null : scan,
              ),
              for (final entry in devices.entries)
                AppCard(
                  title: entry.value.isEmpty ? 'Bluetooth device' : entry.value,
                  onTap: busy ? null : () => connect(entry.key),
                  child: Text(entry.key.remoteId.str),
                ),
            ] else
              AppCard(
                title: devices[watch]?.isNotEmpty == true
                    ? devices[watch]
                    : watch.remoteId.str,
                child: Column(
                  children: [
                    for (final entry in readings.entries)
                      Text('${entry.key}: ${entry.value}'),
                    CupertinoButton(
                      onPressed: busy ? null : () => watch.disconnect(),
                      child: const Text('Disconnect'),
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
