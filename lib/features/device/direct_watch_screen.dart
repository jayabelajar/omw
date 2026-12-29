import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/floating_nav_bar.dart';
import '../home/home_screen.dart';
import '../faces/faces_screen.dart';
import '../apps/apps_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/cards.dart';
import '../../widgets/buttons.dart';

class DirectWatchScreen extends StatefulWidget {
  const DirectWatchScreen({
    super.key,
    required this.address,
    this.name = 'META S1 Lite',
  });
  final String address;
  final String name;
  @override
  State<DirectWatchScreen> createState() => _DirectWatchScreenState();
}

class _DirectWatchScreenState extends State<DirectWatchScreen> {
  static const channel = MethodChannel('omw/watch');
  final age = TextEditingController(),
      height = TextEditingController(),
      weight = TextEditingController();
  bool? male;
  bool wallpaperBusy = false;
  int faceIndex = 0;
  Uint8List? wallpaperPreview;
  int tab = 0;
  bool finding = false;
  DateTime? lastSync;
  final pageScroll = ScrollController();
  bool saved = false, busy = true, connected = false;
  String? message;
  int? battery;
  final measurements = <String, int>{};
  Map? totals;
  List? alarms;
  Map? reminders;
  Timer? monitor;
  Timer? summaryTimer;

  @override
  void initState() {
    super.initState();
    run(() async {
      saved = await channel.invokeMethod<String>('saved') == widget.address;
      if (saved) {
        if (await channel.invokeMethod<bool>('bluetoothAccess') != true) {
          throw PlatformException(
            code: 'permission',
            message: 'Izinkan akses perangkat terdekat.',
          );
        }
        if (await channel.invokeMethod<String>('state') != 'CONNECTED') {
          await channel.invokeMethod('connect', {'address': widget.address});
        }
        connected = true;
        await readSummary();
        wallpaperPreview = await channel.invokeMethod<Uint8List>(
          'wallpaperLast',
        );
      }
    });
    summaryTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (connected &&
          !busy &&
          tab == 0 &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        run(readSummary);
      }
    });
    monitor = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!connected || busy || wallpaperBusy) return;
      try {
        final state = await channel.invokeMethod<String>('state');
        if (mounted && !busy && state != 'CONNECTED') {
          setState(() {
            connected = false;
            tab = 0;
            finding = false;
            lastSync = null;
            battery = null;
            measurements.clear();
            totals = null;
            alarms = null;
            reminders = null;
            message = 'Jam terputus.';
          });
        }
      } on PlatformException {
        /* A command in progress owns the channel. */
      }
    });
  }

  @override
  void dispose() {
    monitor?.cancel();
    summaryTimer?.cancel();
    pageScroll.dispose();
    age.dispose();
    height.dispose();
    weight.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await action();
    } on PlatformException catch (e) {
      message = e.message ?? 'Jam tidak merespons.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> connect() async {
    final args = <String, Object?>{'address': widget.address};
    if (!saved) {
      final a = int.tryParse(age.text),
          h = int.tryParse(height.text),
          w = int.tryParse(weight.text);
      if (male == null ||
          a == null ||
          a < 1 ||
          a > 120 ||
          h == null ||
          h < 50 ||
          h > 250 ||
          w == null ||
          w < 10 ||
          w > 300) {
        setState(() => message = 'Isi profil aktivitas dengan lengkap.');
        return;
      }
      args.addAll({'age': a, 'height': h, 'weight': w, 'male': male});
    }
    await run(() async {
      await channel.invokeMethod('connect', args);
      connected = true;
      saved = true;
      await readSummary();
    });
  }

  Future<void> readSummary() async {
    String? missing;
    try {
      battery = await channel.invokeMethod<int>('battery');
    } on PlatformException catch (e) {
      missing = e.message;
    }
    try {
      totals = await channel.invokeMapMethod('activity');
      lastSync = DateTime.now();
    } on PlatformException catch (e) {
      missing = e.message;
    }
    if (missing != null) message = missing;
  }

  void switchTab(int next) {
    if (next == tab) return;
    setState(() => tab = next);
    if (pageScroll.hasClients) pageScroll.jumpTo(0);
    if (!busy && next == 5) {
      run(() async {
        alarms = await channel.invokeListMethod('alarms');
      });
    }
    if (!busy && next == 6) {
      run(() async {
        reminders = await channel.invokeMapMethod('reminders');
      });
    }
  }

  Widget action(String text, Future<void> Function() f) =>
      CupertinoButton(onPressed: busy ? null : () => run(f), child: Text(text));

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: AppColors.bg,
    child: Stack(
      children: [
        if (connected && tab == 0)
          HomeScreen(
            device: (
              name: widget.name,
              wallpaper: wallpaperPreview,
              battery: battery,
              steps: totals?['steps'] as int?,
              heart: measurements['heart'],
              synced: lastSync == null
                  ? 'Belum disinkronkan'
                  : 'Synced ${lastSync!.hour.toString().padLeft(2, '0')}:${lastSync!.minute.toString().padLeft(2, '0')}',
              finding: finding,
              refresh: () => busy ? Future.value() : run(readSummary),
              find: () => busy
                  ? null
                  : run(() async {
                      await channel.invokeMethod(finding ? 'stopFind' : 'find');
                      finding = !finding;
                    }),
              selectDevice: () => context.go('/pairing'),
              faces: (index) {
                faceIndex = index;
                switchTab(1);
              },
              alarms: () => switchTab(5),
              health: () => switchTab(4),
              settings: () => switchTab(3),
            ),
          )
        else if (connected && tab == 1)
          FacesScreen(
            deviceId: widget.address,
            initialIndex: faceIndex,
            onInstalled: (bytes) {
              if (mounted) setState(() => wallpaperPreview = bytes);
            },
            onTransfer: (v) {
              if (mounted) setState(() => wallpaperBusy = v);
            },
          )
        else if (connected && tab == 2)
          AppsScreen(
            deviceActions: {
              'Activity & sensors': () => switchTab(4),
              'Alarm': () => switchTab(5),
              'Reminders': () => switchTab(6),
            },
          )
        else if (connected && tab == 3)
          SettingsScreen(
            deviceActions: {
              'Pilih perangkat': () => context.go('/pairing'),
              'Alarm': () => switchTab(5),
              'Pengingat dan koneksi': () => switchTab(6),
            },
          )
        else
          SafeArea(
            child: ListView(
              controller: pageScroll,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                Row(
                  children: [
                    const AppLogo(size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'OhMyWatch',
                            style: AppTextStyles.cardTitle(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            widget.name,
                            style: AppTextStyles.caption(AppColors.lime),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: CupertinoIcons.bluetooth,
                      semanticLabel: 'Pilih perangkat',
                      onPressed: busy ? null : () => context.go('/pairing'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!connected) ...[
                  AppCard(
                    icon: CupertinoIcons.bluetooth,
                    title: widget.name,
                    subtitle: busy
                        ? 'Menghubungkan ke jam...'
                        : 'Koneksi terputus',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (busy)
                          const Row(
                            children: [
                              CupertinoActivityIndicator(color: AppColors.lime),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Menyiapkan koneksi Bluetooth & sinkronisasi awal...',
                                ),
                              ),
                            ],
                          )
                        else ...[
                          if (message != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                message!,
                                style: AppTextStyles.body(AppColors.coral),
                              ),
                            ),
                          PrimaryButton(
                            label: 'Pilih Perangkat Lain',
                            icon: CupertinoIcons.arrow_left_right,
                            onPressed: () => context.go('/pairing'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ] else ...[
                  if (tab != 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        {4: 'Aktivitas', 5: 'Alarm', 6: 'Pengaturan'}[tab] ??
                            'OhMyWatch',
                        style: AppTextStyles.hero(),
                      ),
                    ),
                  if (message != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(message!, style: AppTextStyles.body()),
                    ),
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Center(
                        child: CupertinoActivityIndicator(
                          color: AppColors.lime,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 8),
                if (!busy && !connected && !saved) ...[
                  const Text(
                    'Binding baru memakai profil OMW dan dapat menghapus riwayat sebelumnya di jam. Profil aktivitas dikirim ke jam saat menghubungkan.',
                  ),
                  const SizedBox(height: 12),
                  CupertinoSlidingSegmentedControl<bool>(
                    groupValue: male,
                    children: const {true: Text('Pria'), false: Text('Wanita')},
                    onValueChanged: busy
                        ? (_) {}
                        : (v) => setState(() => male = v),
                  ),
                  for (final entry in {
                    age: 'Umur (tahun)',
                    height: 'Tinggi (cm)',
                    weight: 'Berat (kg)',
                  }.entries)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: CupertinoTextField(
                        controller: entry.key,
                        placeholder: entry.value,
                        keyboardType: TextInputType.number,
                        enabled: !busy,
                      ),
                    ),
                ],
                if (!connected)
                  PrimaryButton(
                    label: saved
                        ? 'Sambungkan kembali'
                        : 'Binding dan hubungkan',
                    onPressed: busy ? null : connect,
                  ),

                if (connected && tab == 4) ...[
                  AppCard(
                    title: 'Aktivitas hari ini',
                    child: Column(
                      children: [
                        if (totals != null)
                          Text(
                            "${totals!['steps']} langkah · ${totals!['meters']} m · ${(totals!['kcal'] as num).toStringAsFixed(1)} kcal",
                          ),
                        action('Sinkronkan aktivitas', () async {
                          totals = await channel.invokeMapMethod('activity');
                        }),
                      ],
                    ),
                  ),
                  AppCard(
                    title: 'Sensor jam',
                    child: Column(
                      children: [
                        const Text(
                          'Pakai jam di pergelangan. Pengukuran dapat berlangsung satu menit.',
                        ),
                        for (final sensor in {
                          'heart': 'Detak jantung',
                          'oxygen': 'SpO2',
                        }.entries) ...[
                          if (measurements.containsKey(sensor.key))
                            Text(
                              "${sensor.value}: ${measurements[sensor.key]} ${sensor.key == 'heart' ? 'bpm' : '%'}",
                            ),
                          action('Ukur ${sensor.value}', () async {
                            final sample = await channel.invokeMethod<int>(
                              'measure',
                              {'sensor': sensor.key},
                            );
                            if (sample != null) {
                              measurements[sensor.key] = sample;
                            }
                          }),
                        ],
                      ],
                    ),
                  ),
                ],
                if (connected && tab == 5) ...[
                  AppCard(
                    title: 'Alarm jam',
                    child: Column(
                      children: [
                        if (alarms?.isEmpty == true)
                          const Text('Belum ada alarm.'),
                        for (final a in alarms ?? [])
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${a['hour'].toString().padLeft(2, '0')}:${a['minute'].toString().padLeft(2, '0')}",
                              ),
                              CupertinoButton(
                                onPressed: busy
                                    ? null
                                    : () => run(() async {
                                        final remove =
                                            await showCupertinoDialog<bool>(
                                              context: context,
                                              builder: (ctx) =>
                                                  CupertinoAlertDialog(
                                                    title: const Text(
                                                      'Hapus alarm ini?',
                                                    ),
                                                    actions: [
                                                      CupertinoDialogAction(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              ctx,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'Batal',
                                                        ),
                                                      ),
                                                      CupertinoDialogAction(
                                                        isDestructiveAction:
                                                            true,
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              ctx,
                                                              true,
                                                            ),
                                                        child: const Text(
                                                          'Hapus',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            );
                                        if (remove != true) return;
                                        await channel.invokeMethod(
                                          'removeAlarm',
                                          {'id': a['id']},
                                        );
                                        alarms = await channel.invokeListMethod(
                                          'alarms',
                                        );
                                      }),
                                child: const Icon(CupertinoIcons.delete),
                              ),
                              CupertinoSwitch(
                                value: a['enabled'] == true,
                                onChanged: busy
                                    ? null
                                    : (v) => run(() async {
                                        await channel.invokeMethod(
                                          'toggleAlarm',
                                          {'id': a['id'], 'enabled': v},
                                        );
                                        alarms = await channel.invokeListMethod(
                                          'alarms',
                                        );
                                      }),
                              ),
                            ],
                          ),
                        action('Baca alarm', () async {
                          alarms = await channel.invokeListMethod('alarms');
                        }),
                      ],
                    ),
                  ),
                  action('Tambah alarm harian', () async {
                    var time = DateTime.now();
                    final picked = await showCupertinoModalPopup<bool>(
                      context: context,
                      builder: (ctx) => Container(
                        color: CupertinoColors.systemBackground.resolveFrom(
                          ctx,
                        ),
                        height: 300,
                        child: SafeArea(
                          child: Column(
                            children: [
                              Expanded(
                                child: CupertinoDatePicker(
                                  mode: CupertinoDatePickerMode.time,
                                  use24hFormat: true,
                                  onDateTimeChanged: (value) => time = value,
                                ),
                              ),
                              CupertinoButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Simpan alarm'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (picked != true) return;
                    await channel.invokeMethod('addAlarm', {
                      'hour': time.hour,
                      'minute': time.minute,
                    });
                    alarms = await channel.invokeListMethod('alarms');
                  }),
                ],
                if (connected && tab == 6) ...[
                  AppCard(
                    title: 'Pengingat',
                    child: Column(
                      children: [
                        action('Baca pengingat', () async {
                          reminders = await channel.invokeMapMethod(
                            'reminders',
                          );
                        }),
                        if (reminders != null)
                          for (final item in {
                            'water': 'Minum',
                            'movement': 'Aktivitas',
                            if (reminders!.containsKey('dnd'))
                              'dnd': 'Jangan Ganggu seharian',
                          }.entries)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item.value),
                                CupertinoSwitch(
                                  value: reminders![item.key] == true,
                                  onChanged: busy
                                      ? null
                                      : (enabled) => run(() async {
                                          await channel.invokeMethod(
                                            'setReminder',
                                            {
                                              'kind': item.key,
                                              'enabled': enabled,
                                            },
                                          );
                                          reminders = await channel
                                              .invokeMapMethod('reminders');
                                        }),
                                ),
                              ],
                            ),
                      ],
                    ),
                  ),
                  action('Putuskan koneksi', () async {
                    await channel.invokeMethod('close');
                    connected = false;
                    tab = 0;
                    finding = false;
                    lastSync = null;
                    battery = null;
                    measurements.clear();
                    totals = null;
                    alarms = null;
                    reminders = null;
                  }),
                ],
              ],
            ),
          ),
        if (connected)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingNavBar(
              currentIndex: tab <= 3
                  ? tab
                  : tab == 6
                  ? 3
                  : 2,
              onTap: (next) {
                if (!wallpaperBusy) switchTab(next);
              },
            ),
          ),
      ],
    ),
  );
}
