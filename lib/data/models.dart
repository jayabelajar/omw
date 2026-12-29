import 'package:cupertino_ui/cupertino_ui.dart';
import '../core/tokens.dart';

enum WatchFaceCategory {
  digital('Digital'),
  analog('Analog'),
  sport('Sport'),
  minimal('Minimal');

  const WatchFaceCategory(this.label);
  final String label;
}

enum WatchDialStyle {
  clean('Clean'),
  ticks('Ticks'),
  rings('Rings');

  const WatchDialStyle(this.label);
  final String label;
}

enum WatchComplication {
  none('None', CupertinoIcons.minus_circle),
  weather('Weather', CupertinoIcons.cloud_sun_fill),
  steps('Steps', CupertinoIcons.flame_fill),
  battery('Battery', CupertinoIcons.battery_75_percent),
  calendar('Calendar', CupertinoIcons.calendar);

  const WatchComplication(this.label, this.icon);
  final String label;
  final IconData icon;
}

class WatchFaceConfig {
  const WatchFaceConfig({
    required this.id,
    required this.name,
    required this.category,
    required this.accentColorValue,
    this.dialStyle = WatchDialStyle.ticks,
    this.topComplication = WatchComplication.weather,
    this.rightComplication = WatchComplication.battery,
    this.bottomComplication = WatchComplication.steps,
    this.leftComplication = WatchComplication.calendar,
  });

  final String id;
  final String name;
  final WatchFaceCategory category;
  final int accentColorValue;
  final WatchDialStyle dialStyle;
  final WatchComplication topComplication;
  final WatchComplication rightComplication;
  final WatchComplication bottomComplication;
  final WatchComplication leftComplication;

  Color get accentColor => Color(accentColorValue);

  WatchFaceConfig copyWith({
    String? id,
    String? name,
    WatchFaceCategory? category,
    int? accentColorValue,
    WatchDialStyle? dialStyle,
    WatchComplication? topComplication,
    WatchComplication? rightComplication,
    WatchComplication? bottomComplication,
    WatchComplication? leftComplication,
  }) {
    return WatchFaceConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      dialStyle: dialStyle ?? this.dialStyle,
      topComplication: topComplication ?? this.topComplication,
      rightComplication: rightComplication ?? this.rightComplication,
      bottomComplication: bottomComplication ?? this.bottomComplication,
      leftComplication: leftComplication ?? this.leftComplication,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'accentColorValue': accentColorValue,
    'dialStyle': dialStyle.name,
    'topComplication': topComplication.name,
    'rightComplication': rightComplication.name,
    'bottomComplication': bottomComplication.name,
    'leftComplication': leftComplication.name,
  };

  factory WatchFaceConfig.fromJson(Map<String, dynamic> json) {
    return WatchFaceConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      category: WatchFaceCategory.values.byName(json['category'] as String),
      accentColorValue: json['accentColorValue'] as int,
      dialStyle: WatchDialStyle.values.byName(json['dialStyle'] as String),
      topComplication: WatchComplication.values.byName(
        json['topComplication'] as String,
      ),
      rightComplication: WatchComplication.values.byName(
        json['rightComplication'] as String,
      ),
      bottomComplication: WatchComplication.values.byName(
        json['bottomComplication'] as String,
      ),
      leftComplication: WatchComplication.values.byName(
        json['leftComplication'] as String,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchFaceConfig &&
        other.id == id &&
        other.accentColorValue == accentColorValue &&
        other.dialStyle == dialStyle &&
        other.topComplication == topComplication &&
        other.rightComplication == rightComplication &&
        other.bottomComplication == bottomComplication &&
        other.leftComplication == leftComplication;
  }

  @override
  int get hashCode => Object.hash(
    id,
    accentColorValue,
    dialStyle,
    topComplication,
    rightComplication,
    bottomComplication,
    leftComplication,
  );
}

class WatchAppItem {
  const WatchAppItem({
    required this.id,
    required this.name,
    required this.sizeMb,
    required this.icon,
    required this.enabled,
    required this.installed,
    this.installingProgress,
  });

  final String id;
  final String name;
  final int sizeMb;
  final IconData icon;
  final bool enabled;
  final bool installed;
  final double? installingProgress;

  WatchAppItem copyWith({
    bool? enabled,
    bool? installed,
    double? installingProgress,
    bool clearProgress = false,
  }) {
    return WatchAppItem(
      id: id,
      name: name,
      sizeMb: sizeMb,
      icon: icon,
      enabled: enabled ?? this.enabled,
      installed: installed ?? this.installed,
      installingProgress: clearProgress
          ? null
          : (installingProgress ?? this.installingProgress),
    );
  }
}

class NotificationSettings {
  const NotificationSettings({
    this.mirrorPhone = true,
    this.messages = true,
    this.calls = true,
    this.email = false,
    this.calendar = true,
    this.vibrationStrength = 0.7,
    this.dndEnabled = false,
    this.dndStartHour = 22,
    this.dndStartMinute = 30,
    this.dndEndHour = 7,
    this.dndEndMinute = 0,
  });

  final bool mirrorPhone;
  final bool messages;
  final bool calls;
  final bool email;
  final bool calendar;
  final double vibrationStrength;
  final bool dndEnabled;
  final int dndStartHour;
  final int dndStartMinute;
  final int dndEndHour;
  final int dndEndMinute;

  NotificationSettings copyWith({
    bool? mirrorPhone,
    bool? messages,
    bool? calls,
    bool? email,
    bool? calendar,
    double? vibrationStrength,
    bool? dndEnabled,
    int? dndStartHour,
    int? dndStartMinute,
    int? dndEndHour,
    int? dndEndMinute,
  }) {
    return NotificationSettings(
      mirrorPhone: mirrorPhone ?? this.mirrorPhone,
      messages: messages ?? this.messages,
      calls: calls ?? this.calls,
      email: email ?? this.email,
      calendar: calendar ?? this.calendar,
      vibrationStrength: vibrationStrength ?? this.vibrationStrength,
      dndEnabled: dndEnabled ?? this.dndEnabled,
      dndStartHour: dndStartHour ?? this.dndStartHour,
      dndStartMinute: dndStartMinute ?? this.dndStartMinute,
      dndEndHour: dndEndHour ?? this.dndEndHour,
      dndEndMinute: dndEndMinute ?? this.dndEndMinute,
    );
  }

  Map<String, dynamic> toJson() => {
    'mirrorPhone': mirrorPhone,
    'messages': messages,
    'calls': calls,
    'email': email,
    'calendar': calendar,
    'vibrationStrength': vibrationStrength,
    'dndEnabled': dndEnabled,
    'dndStartHour': dndStartHour,
    'dndStartMinute': dndStartMinute,
    'dndEndHour': dndEndHour,
    'dndEndMinute': dndEndMinute,
  };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      mirrorPhone: json['mirrorPhone'] as bool? ?? true,
      messages: json['messages'] as bool? ?? true,
      calls: json['calls'] as bool? ?? true,
      email: json['email'] as bool? ?? false,
      calendar: json['calendar'] as bool? ?? true,
      vibrationStrength: (json['vibrationStrength'] as num?)?.toDouble() ?? 0.7,
      dndEnabled: json['dndEnabled'] as bool? ?? false,
      dndStartHour: json['dndStartHour'] as int? ?? 22,
      dndStartMinute: json['dndStartMinute'] as int? ?? 30,
      dndEndHour: json['dndEndHour'] as int? ?? 7,
      dndEndMinute: json['dndEndMinute'] as int? ?? 0,
    );
  }
}

class WatchSettings {
  const WatchSettings({
    this.brightness = 0.8,
    this.alwaysOnDisplay = true,
    this.soundAndVibration = true,
    this.batterySaver = false,
    this.wifiEnabled = true,
    this.lteEnabled = false,
    this.pinEnabled = true,
    this.pinCode = '2580',
  });

  final double brightness;
  final bool alwaysOnDisplay;
  final bool soundAndVibration;
  final bool batterySaver;
  final bool wifiEnabled;
  final bool lteEnabled;
  final bool pinEnabled;
  final String pinCode;

  WatchSettings copyWith({
    double? brightness,
    bool? alwaysOnDisplay,
    bool? soundAndVibration,
    bool? batterySaver,
    bool? wifiEnabled,
    bool? lteEnabled,
    bool? pinEnabled,
    String? pinCode,
  }) {
    return WatchSettings(
      brightness: brightness ?? this.brightness,
      alwaysOnDisplay: alwaysOnDisplay ?? this.alwaysOnDisplay,
      soundAndVibration: soundAndVibration ?? this.soundAndVibration,
      batterySaver: batterySaver ?? this.batterySaver,
      wifiEnabled: wifiEnabled ?? this.wifiEnabled,
      lteEnabled: lteEnabled ?? this.lteEnabled,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinCode: pinCode ?? this.pinCode,
    );
  }

  Map<String, dynamic> toJson() => {
    'brightness': brightness,
    'alwaysOnDisplay': alwaysOnDisplay,
    'soundAndVibration': soundAndVibration,
    'batterySaver': batterySaver,
    'wifiEnabled': wifiEnabled,
    'lteEnabled': lteEnabled,
    'pinEnabled': pinEnabled,
    'pinCode': pinCode,
  };

  factory WatchSettings.fromJson(Map<String, dynamic> json) {
    return WatchSettings(
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0.8,
      alwaysOnDisplay: json['alwaysOnDisplay'] as bool? ?? true,
      soundAndVibration: json['soundAndVibration'] as bool? ?? true,
      batterySaver: json['batterySaver'] as bool? ?? false,
      wifiEnabled: json['wifiEnabled'] as bool? ?? true,
      lteEnabled: json['lteEnabled'] as bool? ?? false,
      pinEnabled: json['pinEnabled'] as bool? ?? true,
      pinCode: json['pinCode'] as String? ?? '2580',
    );
  }
}

class PermissionSettings {
  const PermissionSettings({
    this.bluetooth = true,
    this.notifications = true,
    this.location = true,
    this.healthData = true,
  });

  final bool bluetooth;
  final bool notifications;
  final bool location;
  final bool healthData;

  PermissionSettings copyWith({
    bool? bluetooth,
    bool? notifications,
    bool? location,
    bool? healthData,
  }) {
    return PermissionSettings(
      bluetooth: bluetooth ?? this.bluetooth,
      notifications: notifications ?? this.notifications,
      location: location ?? this.location,
      healthData: healthData ?? this.healthData,
    );
  }
}

class HealthSummary {
  const HealthSummary({
    required this.heartRateBpm,
    required this.avgRestingBpm,
    required this.pulseRange,
    required this.steps,
    required this.calories,
    required this.sleepDuration,
    required this.bloodOxygen,
    required this.heartRate14Days,
  });

  final int heartRateBpm;
  final int avgRestingBpm;
  final String pulseRange;
  final int steps;
  final int calories;
  final String sleepDuration;
  final int bloodOxygen;
  final List<int> heartRate14Days;
}

enum UpdateStage {
  idle('Ready'),
  downloading('Downloading'),
  installing('Installing'),
  restarting('Restarting'),
  completed('Up to date'),
  failed('Update failed');

  const UpdateStage(this.label);
  final String label;
}

class UpdateInfo {
  const UpdateInfo({
    this.version = '2.1.0',
    this.sizeMb = 340,
    this.releaseNotes = const [
      'Improved raise-to-wake responsiveness by 18%',
      'Added adaptive battery saver for multi-day travel',
      'Refined optical heart rate filtering during workouts',
      'Security patches and Bluetooth stability fixes',
    ],
    this.available = true,
    this.stage = UpdateStage.idle,
    this.progress = 0.0,
    this.errorMessage,
  });

  final String version;
  final int sizeMb;
  final List<String> releaseNotes;
  final bool available;
  final UpdateStage stage;
  final double progress;
  final String? errorMessage;

  UpdateInfo copyWith({
    bool? available,
    UpdateStage? stage,
    double? progress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UpdateInfo(
      version: version,
      sizeMb: sizeMb,
      releaseNotes: releaseNotes,
      available: available ?? this.available,
      stage: stage ?? this.stage,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class StorageBreakdown {
  const StorageBreakdown({
    this.appsGb = 2.8,
    this.musicGb = 3.6,
    this.photosGb = 1.4,
    this.systemGb = 4.2,
    this.totalGb = 32.0,
  });

  final double appsGb;
  final double musicGb;
  final double photosGb;
  final double systemGb;
  final double totalGb;

  double get usedGb => appsGb + musicGb + photosGb + systemGb;
  double get usedRatio => (usedGb / totalGb).clamp(0.0, 1.0);
}

class WatchState {
  const WatchState({
    required this.isPaired,
    required this.permissionsGranted,
    required this.deviceName,
    required this.model,
    required this.firmware,
    required this.serial,
    required this.isConnected,
    required this.isSyncing,
    required this.syncProgress,
    required this.lastSyncedText,
    required this.batteryPercent,
    required this.batteryHistory24h,
    required this.memoryPercent,
    required this.signalPercent,
    required this.silentMode,
    required this.playingSound,
    required this.lostMode,
    required this.lastKnownLocation,
    required this.distanceMeters,
    required this.faces,
    required this.activeFaceId,
    required this.apps,
    required this.forceEmptyApps,
    required this.notifications,
    required this.settings,
    required this.permissions,
    required this.health,
    required this.update,
    required this.storage,
  });

  final bool isPaired;
  final bool permissionsGranted;
  final String deviceName;
  final String model;
  final String firmware;
  final String serial;
  final bool isConnected;
  final bool isSyncing;
  final double syncProgress;
  final String lastSyncedText;
  final int batteryPercent;
  final List<double> batteryHistory24h;
  final double memoryPercent;
  final double signalPercent;
  final bool silentMode;
  final bool playingSound;
  final bool lostMode;
  final String lastKnownLocation;
  final int distanceMeters;
  final List<WatchFaceConfig> faces;
  final String activeFaceId;
  final List<WatchAppItem> apps;
  final bool forceEmptyApps;
  final NotificationSettings notifications;
  final WatchSettings settings;
  final PermissionSettings permissions;
  final HealthSummary health;
  final UpdateInfo update;
  final StorageBreakdown storage;

  bool get isLowBattery => batteryPercent < 20;

  WatchFaceConfig get activeFace => faces.firstWhere(
    (f) => f.id == activeFaceId,
    orElse: () => faces.first,
  );

  List<WatchAppItem> get installedApps =>
      forceEmptyApps ? const [] : apps.where((a) => a.installed).toList();

  List<WatchAppItem> get availableApps =>
      apps.where((a) => !a.installed).toList();

  WatchState copyWith({
    bool? isPaired,
    bool? permissionsGranted,
    String? firmware,
    bool? isConnected,
    bool? isSyncing,
    double? syncProgress,
    String? lastSyncedText,
    int? batteryPercent,
    List<double>? batteryHistory24h,
    double? memoryPercent,
    double? signalPercent,
    bool? silentMode,
    bool? playingSound,
    bool? lostMode,
    List<WatchFaceConfig>? faces,
    String? activeFaceId,
    List<WatchAppItem>? apps,
    bool? forceEmptyApps,
    NotificationSettings? notifications,
    WatchSettings? settings,
    PermissionSettings? permissions,
    UpdateInfo? update,
    StorageBreakdown? storage,
  }) {
    return WatchState(
      isPaired: isPaired ?? this.isPaired,
      permissionsGranted: permissionsGranted ?? this.permissionsGranted,
      deviceName: deviceName,
      model: model,
      firmware: firmware ?? this.firmware,
      serial: serial,
      isConnected: isConnected ?? this.isConnected,
      isSyncing: isSyncing ?? this.isSyncing,
      syncProgress: syncProgress ?? this.syncProgress,
      lastSyncedText: lastSyncedText ?? this.lastSyncedText,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      batteryHistory24h: batteryHistory24h ?? this.batteryHistory24h,
      memoryPercent: memoryPercent ?? this.memoryPercent,
      signalPercent: signalPercent ?? this.signalPercent,
      silentMode: silentMode ?? this.silentMode,
      playingSound: playingSound ?? this.playingSound,
      lostMode: lostMode ?? this.lostMode,
      lastKnownLocation: lastKnownLocation,
      distanceMeters: distanceMeters,
      faces: faces ?? this.faces,
      activeFaceId: activeFaceId ?? this.activeFaceId,
      apps: apps ?? this.apps,
      forceEmptyApps: forceEmptyApps ?? this.forceEmptyApps,
      notifications: notifications ?? this.notifications,
      settings: settings ?? this.settings,
      permissions: permissions ?? this.permissions,
      health: health,
      update: update ?? this.update,
      storage: storage ?? this.storage,
    );
  }

  static List<WatchFaceConfig> defaultFaces() => [
    WatchFaceConfig(
      id: 'pulse_lime',
      name: 'Pulse Lime',
      category: WatchFaceCategory.digital,
      accentColorValue: AppColors.lime.toARGB32(),
      dialStyle: WatchDialStyle.rings,
    ),
    WatchFaceConfig(
      id: 'neon_grid',
      name: 'Neon Grid',
      category: WatchFaceCategory.digital,
      accentColorValue: AppColors.blue.toARGB32(),
      dialStyle: WatchDialStyle.clean,
    ),
    WatchFaceConfig(
      id: 'solar_chrono',
      name: 'Solar Chrono',
      category: WatchFaceCategory.digital,
      accentColorValue: AppColors.yellow.toARGB32(),
      dialStyle: WatchDialStyle.ticks,
    ),
    WatchFaceConfig(
      id: 'atelier_classic',
      name: 'Atelier',
      category: WatchFaceCategory.analog,
      accentColorValue: AppColors.textPrimary.toARGB32(),
      dialStyle: WatchDialStyle.ticks,
    ),
    WatchFaceConfig(
      id: 'midnight_dial',
      name: 'Midnight',
      category: WatchFaceCategory.analog,
      accentColorValue: AppColors.coral.toARGB32(),
      dialStyle: WatchDialStyle.rings,
    ),
    WatchFaceConfig(
      id: 'brass_orbit',
      name: 'Brass Orbit',
      category: WatchFaceCategory.analog,
      accentColorValue: AppColors.yellow.toARGB32(),
      dialStyle: WatchDialStyle.clean,
    ),
    WatchFaceConfig(
      id: 'velocity',
      name: 'Velocity',
      category: WatchFaceCategory.sport,
      accentColorValue: AppColors.green.toARGB32(),
      dialStyle: WatchDialStyle.rings,
    ),
    WatchFaceConfig(
      id: 'apex_track',
      name: 'Apex Track',
      category: WatchFaceCategory.sport,
      accentColorValue: AppColors.coral.toARGB32(),
      dialStyle: WatchDialStyle.ticks,
    ),
    WatchFaceConfig(
      id: 'aero_split',
      name: 'Aero Split',
      category: WatchFaceCategory.sport,
      accentColorValue: AppColors.lime.toARGB32(),
      dialStyle: WatchDialStyle.clean,
    ),
    WatchFaceConfig(
      id: 'pure_mono',
      name: 'Pure Mono',
      category: WatchFaceCategory.minimal,
      accentColorValue: AppColors.textPrimary.toARGB32(),
      dialStyle: WatchDialStyle.clean,
    ),
    WatchFaceConfig(
      id: 'horizon_dot',
      name: 'Horizon Dot',
      category: WatchFaceCategory.minimal,
      accentColorValue: AppColors.blue.toARGB32(),
      dialStyle: WatchDialStyle.ticks,
    ),
    WatchFaceConfig(
      id: 'ember_line',
      name: 'Ember Line',
      category: WatchFaceCategory.minimal,
      accentColorValue: AppColors.pink.toARGB32(),
      dialStyle: WatchDialStyle.rings,
    ),
  ];

  static List<WatchAppItem> defaultApps() => const [
    WatchAppItem(
      id: 'compass',
      name: 'Compass Pro',
      sizeMb: 28,
      icon: CupertinoIcons.compass_fill,
      enabled: true,
      installed: true,
    ),
    WatchAppItem(
      id: 'music',
      name: 'Offline Music',
      sizeMb: 142,
      icon: CupertinoIcons.music_note_2,
      enabled: true,
      installed: true,
    ),
    WatchAppItem(
      id: 'weather',
      name: 'SkyCast',
      sizeMb: 19,
      icon: CupertinoIcons.cloud_sun_fill,
      enabled: true,
      installed: true,
    ),
    WatchAppItem(
      id: 'wallet',
      name: 'OMW Pay',
      sizeMb: 34,
      icon: CupertinoIcons.creditcard_fill,
      enabled: false,
      installed: true,
    ),
    WatchAppItem(
      id: 'camera',
      name: 'Shutter Remote',
      sizeMb: 16,
      icon: CupertinoIcons.camera_fill,
      enabled: true,
      installed: false,
    ),
    WatchAppItem(
      id: 'voice',
      name: 'Voice Memos',
      sizeMb: 44,
      icon: CupertinoIcons.mic_fill,
      enabled: true,
      installed: false,
    ),
    WatchAppItem(
      id: 'transit',
      name: 'Metro Pass',
      sizeMb: 25,
      icon: CupertinoIcons.tram_fill,
      enabled: true,
      installed: false,
    ),
  ];

  factory WatchState.initial() {
    return WatchState(
      isPaired: false,
      permissionsGranted: false,
      deviceName: 'Demo Watch',
      model: 'OW-100 Titanium',
      firmware: '2.0.4',
      serial: 'ORB1-8842-XK9',
      isConnected: true,
      isSyncing: false,
      syncProgress: 0.0,
      lastSyncedText: 'Synced 2 min ago',
      batteryPercent: 78,
      batteryHistory24h: const [100, 96, 93, 89, 86, 82, 80, 78],
      memoryPercent: 0.54,
      signalPercent: 0.92,
      silentMode: false,
      playingSound: false,
      lostMode: false,
      lastKnownLocation: '420 Market St, Suite 4B',
      distanceMeters: 4,
      faces: defaultFaces(),
      activeFaceId: 'pulse_lime',
      apps: defaultApps(),
      forceEmptyApps: false,
      notifications: const NotificationSettings(),
      settings: const WatchSettings(),
      permissions: const PermissionSettings(),
      health: const HealthSummary(
        heartRateBpm: 74,
        avgRestingBpm: 68,
        pulseRange: '64-84 bpm',
        steps: 8420,
        calories: 540,
        sleepDuration: '7h 45m',
        bloodOxygen: 98,
        heartRate14Days: [68, 72, 75, 79, 74, 70, 81, 86, 77, 73, 69, 72, 74, 76],
      ),
      update: const UpdateInfo(),
      storage: const StorageBreakdown(),
    );
  }
}
