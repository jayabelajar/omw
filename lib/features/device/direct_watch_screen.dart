import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../widgets/indicators.dart';
import '../../data/models.dart';
import '../../widgets/watch_preview.dart';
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
  final previewFace = WatchState.defaultFaces().first;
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
      if (!connected || busy) return;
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
    if (!busy && next == 2) {
      run(() async {
        alarms = await channel.invokeListMethod('alarms');
      });
    }
    if (!busy && next == 3) {
      run(() async {
        reminders = await channel.invokeMapMethod('reminders');
      });
    }
  }

  Widget home() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        child: Row(
          children: [
            if (battery != null)
              BatteryRing(
                percent: battery!,
                size: 108,
                child: ExcludeSemantics(
                  child: WatchPreview(
                    face: previewFace,
                    size: 82,
                    showComplications: false,
                    centerLabel: 'OMW',
                  ),
                ),
              )
            else
              const SizedBox(
                width: 100,
                height: 100,
                child: Center(child: Icon(CupertinoIcons.clock, size: 42)),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name, style: AppTextStyles.title()),
                  const SizedBox(height: 6),
                  Text(
                    battery == null
                        ? 'Terhubung'
                        : 'Terhubung \u2022 $battery%',
                    style: AppTextStyles.body(AppColors.green),
                  ),
                  if (lastSync != null)
                    Text(
                      'Sinkron ${lastSync!.hour.toString().padLeft(2, '0')}:${lastSync!.minute.toString().padLeft(2, '0')}',
                      style: AppTextStyles.caption(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.cardGap),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SquareCard(
              title: 'Cari jam',
              icon: CupertinoIcons.location_fill,
              iconColor: AppColors.lime,
              value: finding ? 'Mencari' : 'Siap',
              caption: finding ? 'Ketuk untuk berhenti' : 'Bunyikan jam',
              onTap: busy
                  ? null
                  : () => run(() async {
                      await channel.invokeMethod(finding ? 'stopFind' : 'find');
                      finding = !finding;
                    }),
            ),
          ),
          const SizedBox(width: AppSpacing.cardGap),
          Expanded(
            child: SquareCard(
              title: 'Alarm',
              icon: CupertinoIcons.alarm,
              value: alarms == null ? 'Lihat alarm' : '${alarms!.length} alarm',
              caption: 'Atur jadwal',
              onTap: () => switchTab(2),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.cardGap),
      AppCard(
        icon: CupertinoIcons.heart_fill,
        title: 'Aktivitas hari ini',
        showArrow: true,
        onTap: () => switchTab(1),
        child: Text(
          totals == null
              ? 'Belum ada pembacaan'
              : "${totals!['steps']} langkah \u00b7 ${totals!['meters']} m \u00b7 ${(totals!['kcal'] as num).toStringAsFixed(1)} kcal",
          style: AppTextStyles.body(),
        ),
      ),
      const SizedBox(height: AppSpacing.cardGap),
      AppCard(
        icon: CupertinoIcons.bell_fill,
        title: 'Pengingat',
        showArrow: true,
        onTap: () => switchTab(3),
        child: Text('Minum dan aktivitas', style: AppTextStyles.caption()),
      ),
      action('Sinkronkan sekarang', readSummary),
    ],
  );

  Widget action(String text, Future<void> Function() f) =>
      CupertinoButton(onPressed: busy ? null : () => run(f), child: Text(text));

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: AppColors.bg,
    child: Stack(
      children: [
        SafeArea(
          child: ListView(
            controller: pageScroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _OmwAvatar(),
                  Text('OhMyWatch', style: AppTextStyles.cardTitle()),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: busy ? null : () => context.go('/pairing'),
                    child: const Icon(
                      CupertinoIcons.bluetooth,
                      semanticLabel: 'Pilih perangkat',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!connected)
                Text('Hubungkan ke OMW', style: AppTextStyles.hero()),
              if (busy && !connected) const Text('Menghubungkan ke jam...'),
              if (connected && tab != 0)
                Text(
                  ['', 'Aktivitas', 'Alarm', 'Pengaturan'][tab],
                  style: AppTextStyles.hero(),
                ),
              if (message != null) Text(message!, style: AppTextStyles.body()),
              if (busy) const CupertinoActivityIndicator(),
              const SizedBox(height: 8),
              if (!connected && !saved) ...[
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
                  label: saved ? 'Sambungkan kembali' : 'Binding dan hubungkan',
                  onPressed: busy ? null : connect,
                ),
              if (connected && tab == 0) home(),
              if (connected && tab == 1) ...[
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
                          if (sample != null) measurements[sensor.key] = sample;
                        }),
                      ],
                    ],
                  ),
                ),
              ],
              if (connected && tab == 2) ...[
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
                                                      isDestructiveAction: true,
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
                      color: CupertinoColors.systemBackground.resolveFrom(ctx),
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
              if (connected && tab == 3) ...[
                AppCard(
                  title: 'Pengingat',
                  child: Column(
                    children: [
                      action('Baca pengingat', () async {
                        reminders = await channel.invokeMapMethod('reminders');
                      }),
                      if (reminders != null)
                        for (final item in {
                          'water': 'Minum',
                          'movement': 'Aktivitas',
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
              currentIndex: tab,
              onTap: switchTab,
              items: const [
                (icon: CupertinoIcons.home, label: 'Beranda'),
                (icon: CupertinoIcons.heart_fill, label: 'Aktivitas'),
                (icon: CupertinoIcons.alarm, label: 'Alarm'),
                (icon: CupertinoIcons.gear_solid, label: 'Pengaturan'),
              ],
            ),
          ),
      ],
    ),
  );
}

class _OmwAvatar extends StatelessWidget {
  const _OmwAvatar();
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: [AppColors.lime, AppColors.blue]),
    ),
    child: Text('OMW', style: AppTextStyles.caption(AppColors.bg)),
  );
}
