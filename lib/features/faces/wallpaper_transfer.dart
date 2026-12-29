import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

const wallpaperAssets = [
  'yoru',
  'raiden',
  'sakura',
  'hoshi',
  'shenhe',
  'eula',
  'yelan',
  'yaeMiko',
  'ningguang',
  'yelanAzure',
  'tsaritsa',
  'yelanNoir',
];

class WallpaperPhoto {
  const WallpaperPhoto(this.name, {this.asset, this.bytes});
  final String name;
  final String? asset;
  final Uint8List? bytes;
  Future<Uint8List> read() async {
    if (bytes != null) return bytes!;
    final data = await rootBundle.load(asset!);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  Widget image(double size, {double aspect = 1}) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.16),
    child: SizedBox(
      width: size * aspect,
      height: size,
      child: bytes != null
          ? Image.memory(bytes!, fit: BoxFit.cover)
          : Image.asset(asset!, fit: BoxFit.cover),
    ),
  );

  static Future<WallpaperPhoto?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 90,
    );
    if (file == null) return null;
    return WallpaperPhoto('My photo', bytes: await file.readAsBytes());
  }
}

class WallpaperTransfer {
  static const channel = MethodChannel('omw/watch');

  static Future<Map> options() async =>
      await channel.invokeMapMethod('wallpaperOptions') ??
      (throw StateError('Jam tidak memberi informasi dial.'));

  static Future<void> send(
    WallpaperPhoto photo,
    int slot,
    ValueChanged<String> onProgress, {
    Uint8List? imageBytes,
    String position = 'bottom',
  }) async {
    var fetching = false;
    final timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (fetching) return;
      fetching = true;
      try {
        final value = await channel.invokeMethod<String>('wallpaperProgress');
        if (value != null) onProgress(value);
      } on PlatformException {
        /* The transfer reports its own result. */
      } finally {
        fetching = false;
      }
    });
    try {
      await channel.invokeMethod('wallpaperInstall', {
        'image': imageBytes ?? await photo.read(),
        'slot': slot,
        'position': position,
      });
    } finally {
      timer.cancel();
    }
  }
}
