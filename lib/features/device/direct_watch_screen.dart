import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/buttons.dart';

class DirectWatchScreen extends StatefulWidget {
  const DirectWatchScreen({super.key, required this.address});
  final String address;
  @override
  State<DirectWatchScreen> createState() => _DirectWatchScreenState();
}

class _DirectWatchScreenState extends State<DirectWatchScreen> {
  static const channel = MethodChannel('omw/watch');
  final age = TextEditingController(),
      height = TextEditingController(),
      weight = TextEditingController();
  bool? male;
  bool saved = false, busy = true, connected = false;
  String? message;
  int? battery;
  final measurements = <String, int>{};
  Map? totals;
  List? alarms;
  Map? reminders;
  Timer? monitor;

  @override
  void initState() {
    super.initState();
    run(() async {
      saved = await channel.invokeMethod<String>('saved') == widget.address;
      connected =
          saved && await channel.invokeMethod<String>('state') == 'CONNECTED';
    });
    monitor = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!connected || busy) return;
      try {
        final state = await channel.invokeMethod<String>('state');
        if (mounted && !busy && state != 'CONNECTED') {
          setState(() {
            connected = false;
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
      battery = await channel.invokeMethod<int>('battery');
    });
  }

  Widget action(String text, Future<void> Function() f) =>
      CupertinoButton(onPressed: busy ? null : () => run(f), child: Text(text));

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    navigationBar: const CupertinoNavigationBar(middle: Text('META S1 Lite')),
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            connected ? 'Kontrol jam' : 'Hubungkan ke OMW',
            style: AppTextStyles.hero(),
          ),
          const SizedBox(height: 12),
          if (!connected && !saved) ...[
            const Text(
              'Binding baru memakai profil OMW dan dapat menghapus riwayat sebelumnya di jam. Profil aktivitas dikirim ke jam saat menghubungkan.',
            ),
            const SizedBox(height: 12),
            CupertinoSlidingSegmentedControl<bool>(
              groupValue: male,
              children: const {true: Text('Pria'), false: Text('Wanita')},
              onValueChanged: busy ? (_) {} : (v) => setState(() => male = v),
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
          if (connected) ...[
            AppCard(
              title: 'Baterai',
              child: Column(
                children: [
                  Text(battery == null ? 'Belum dibaca' : '$battery%'),
                  action('Baca baterai', () async {
                    battery = await channel.invokeMethod<int>('battery');
                  }),
                ],
              ),
            ),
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
              title: 'Alarm jam',
              child: Column(
                children: [
                  if (alarms?.isEmpty == true) const Text('Belum ada alarm.'),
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
                                        builder: (ctx) => CupertinoAlertDialog(
                                          title: const Text('Hapus alarm ini?'),
                                          actions: [
                                            CupertinoDialogAction(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, false),
                                              child: const Text('Batal'),
                                            ),
                                            CupertinoDialogAction(
                                              isDestructiveAction: true,
                                              onPressed: () =>
                                                  Navigator.pop(ctx, true),
                                              child: const Text('Hapus'),
                                            ),
                                          ],
                                        ),
                                      );
                                  if (remove != true) return;
                                  await channel.invokeMethod('removeAlarm', {
                                    'id': a['id'],
                                  });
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
                                  await channel.invokeMethod('toggleAlarm', {
                                    'id': a['id'],
                                    'enabled': v,
                                  });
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
                                    await channel.invokeMethod('setReminder', {
                                      'kind': item.key,
                                      'enabled': enabled,
                                    });
                                    reminders = await channel.invokeMapMethod(
                                      'reminders',
                                    );
                                  }),
                          ),
                        ],
                      ),
                ],
              ),
            ),
            action('Cari jam', () async {
              await channel.invokeMethod('find');
              message = 'Perintah cari jam terkirim.';
            }),
            action('Hentikan pencarian', () async {
              await channel.invokeMethod('stopFind');
            }),
            action('Putuskan koneksi', () async {
              await channel.invokeMethod('close');
              connected = false;
              battery = null;
              measurements.clear();
              totals = null;
              alarms = null;
              reminders = null;
            }),
          ],
          if (busy) const CupertinoActivityIndicator(),
          if (message != null) Text(message!),
        ],
      ),
    ),
  );
}
