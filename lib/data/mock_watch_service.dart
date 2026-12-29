import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'watch_service.dart';

class MockWatchService implements WatchService {
  bool simulateUpdateFailure = false;

  @override
  Future<void> pairWatch({String? manualCode}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (manualCode != null && manualCode.trim().length < 4) {
      throw Exception('Invalid pairing code. Enter at least 4 characters.');
    }
  }

  @override
  Future<void> syncWatch(void Function(double progress) onProgress) async {
    for (var i = 1; i <= 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 140));
      onProgress(i / 5);
    }
  }

  @override
  Future<void> restartWatch() async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
  }

  @override
  Future<void> unpairWatch() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<void> setWatchFace(WatchFaceConfig face) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
  }

  @override
  Future<void> toggleApp(String appId, bool enabled) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  @override
  Future<void> installApp(
    String appId,
    void Function(double progress) onProgress,
  ) async {
    for (var i = 1; i <= 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      onProgress(i / 5);
    }
  }

  @override
  Future<void> uninstallApp(String appId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> setSilentMode(bool enabled) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  @override
  Future<void> setPlaySound(bool playing) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  @override
  Future<void> setLostMode(bool enabled) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  @override
  Future<void> startUpdate(
    void Function(UpdateStage stage, double progress) onProgress,
  ) async {
    onProgress(UpdateStage.downloading, 0.05);
    for (var i = 1; i <= 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 240));
      if (simulateUpdateFailure && i == 3) {
        throw Exception('Connection dropped while downloading package.');
      }
      onProgress(UpdateStage.downloading, i / 5);
    }
    onProgress(UpdateStage.installing, 0.1);
    for (var i = 1; i <= 4; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 260));
      onProgress(UpdateStage.installing, i / 4);
    }
    onProgress(UpdateStage.restarting, 0.5);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    onProgress(UpdateStage.completed, 1.0);
  }
}

final watchServiceProvider = Provider<WatchService>((ref) => MockWatchService());

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

class WatchController extends Notifier<WatchState> {
  static const _kPairedKey = 'orbit_paired';
  static const _kPermsKey = 'orbit_perms';
  static const _kActiveFaceKey = 'orbit_active_face';
  static const _kFacesKey = 'orbit_faces';
  static const _kNotificationsKey = 'orbit_notifications';
  static const _kSettingsKey = 'orbit_settings';
  static const _kSilentModeKey = 'orbit_silent';

  WatchService get _service => ref.read(watchServiceProvider);
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  WatchState build() {
    final base = WatchState.initial();
    final isPaired = _prefs.getBool(_kPairedKey) ?? false;
    final permsGranted = _prefs.getBool(_kPermsKey) ?? false;
    final activeFaceId = _prefs.getString(_kActiveFaceKey) ?? base.activeFaceId;
    final silentMode = _prefs.getBool(_kSilentModeKey) ?? false;

    var faces = base.faces;
    final facesRaw = _prefs.getString(_kFacesKey);
    if (facesRaw != null) {
      try {
        final decoded = (jsonDecode(facesRaw) as List<dynamic>)
            .map((e) => WatchFaceConfig.fromJson(e as Map<String, dynamic>))
            .toList();
        if (decoded.isNotEmpty) faces = decoded;
      } catch (_) {}
    }

    var notifications = base.notifications;
    final notifRaw = _prefs.getString(_kNotificationsKey);
    if (notifRaw != null) {
      try {
        notifications = NotificationSettings.fromJson(
          jsonDecode(notifRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    var settings = base.settings;
    final settingsRaw = _prefs.getString(_kSettingsKey);
    if (settingsRaw != null) {
      try {
        settings = WatchSettings.fromJson(
          jsonDecode(settingsRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    return base.copyWith(
      isPaired: isPaired,
      permissionsGranted: permsGranted,
      activeFaceId: activeFaceId,
      faces: faces,
      notifications: notifications,
      settings: settings,
      silentMode: silentMode,
    );
  }

  Future<void> completePairing({String? manualCode}) async {
    await _service.pairWatch(manualCode: manualCode);
    await _prefs.setBool(_kPairedKey, true);
    state = state.copyWith(isPaired: true, isConnected: true);
  }

  void updatePermission({
    bool? bluetooth,
    bool? notifications,
    bool? location,
    bool? healthData,
  }) {
    state = state.copyWith(
      permissions: state.permissions.copyWith(
        bluetooth: bluetooth,
        notifications: notifications,
        location: location,
        healthData: healthData,
      ),
    );
  }

  Future<void> completePermissions() async {
    await _prefs.setBool(_kPermsKey, true);
    state = state.copyWith(permissionsGranted: true);
  }

  Future<void> syncNow() async {
    if (!state.isConnected || state.isSyncing) return;
    state = state.copyWith(isSyncing: true, syncProgress: 0.05);
    await _service.syncWatch((progress) {
      state = state.copyWith(syncProgress: progress);
    });
    state = state.copyWith(
      isSyncing: false,
      syncProgress: 1.0,
      lastSyncedText: 'Synced just now',
    );
  }

  Future<void> reconnect() async {
    state = state.copyWith(isSyncing: true, syncProgress: 0.2);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    state = state.copyWith(
      isConnected: true,
      isSyncing: false,
      syncProgress: 1.0,
      lastSyncedText: 'Synced just now',
    );
  }

  Future<void> toggleSilentMode(bool enabled) async {
    state = state.copyWith(silentMode: enabled);
    await _prefs.setBool(_kSilentModeKey, enabled);
    await _service.setSilentMode(enabled);
  }

  Future<void> selectWatchFace(String faceId) async {
    final face = state.faces.firstWhere(
      (f) => f.id == faceId,
      orElse: () => state.activeFace,
    );
    state = state.copyWith(activeFaceId: face.id);
    await _prefs.setString(_kActiveFaceKey, face.id);
    await _service.setWatchFace(face);
  }

  Future<void> saveCustomizedFace(WatchFaceConfig updated) async {
    final nextFaces = [
      for (final f in state.faces)
        if (f.id == updated.id) updated else f,
    ];
    state = state.copyWith(faces: nextFaces, activeFaceId: updated.id);
    await _prefs.setString(
      _kFacesKey,
      jsonEncode(nextFaces.map((e) => e.toJson()).toList()),
    );
    await _prefs.setString(_kActiveFaceKey, updated.id);
    await _service.setWatchFace(updated);
  }

  Future<void> toggleApp(String appId, bool enabled) async {
    final nextApps = [
      for (final a in state.apps)
        if (a.id == appId) a.copyWith(enabled: enabled) else a,
    ];
    state = state.copyWith(apps: nextApps);
    await _service.toggleApp(appId, enabled);
  }

  Future<void> installApp(String appId) async {
    state = state.copyWith(
      apps: [
        for (final a in state.apps)
          if (a.id == appId) a.copyWith(installingProgress: 0.05) else a,
      ],
    );
    await _service.installApp(appId, (progress) {
      state = state.copyWith(
        apps: [
          for (final a in state.apps)
            if (a.id == appId) a.copyWith(installingProgress: progress) else a,
        ],
      );
    });
    final target = state.apps.firstWhere((a) => a.id == appId);
    final addedGb = target.sizeMb / 1024.0;
    state = state.copyWith(
      apps: [
        for (final a in state.apps)
          if (a.id == appId)
            a.copyWith(installed: true, enabled: true, clearProgress: true)
          else
            a,
      ],
      storage: StorageBreakdown(
        appsGb: double.parse((state.storage.appsGb + addedGb).toStringAsFixed(2)),
        musicGb: state.storage.musicGb,
        photosGb: state.storage.photosGb,
        systemGb: state.storage.systemGb,
        totalGb: state.storage.totalGb,
      ),
    );
  }

  Future<void> uninstallApp(String appId) async {
    final target = state.apps.firstWhere((a) => a.id == appId);
    final removedGb = target.sizeMb / 1024.0;
    state = state.copyWith(
      apps: [
        for (final a in state.apps)
          if (a.id == appId)
            a.copyWith(installed: false, clearProgress: true)
          else
            a,
      ],
      storage: StorageBreakdown(
        appsGb: (state.storage.appsGb - removedGb).clamp(0.4, 32.0),
        musicGb: state.storage.musicGb,
        photosGb: state.storage.photosGb,
        systemGb: state.storage.systemGb,
        totalGb: state.storage.totalGb,
      ),
    );
    await _service.uninstallApp(appId);
  }

  Future<void> updateNotifications(NotificationSettings next) async {
    state = state.copyWith(notifications: next);
    await _prefs.setString(_kNotificationsKey, jsonEncode(next.toJson()));
  }

  Future<void> updateSettings(WatchSettings next) async {
    state = state.copyWith(settings: next);
    await _prefs.setString(_kSettingsKey, jsonEncode(next.toJson()));
  }

  Future<void> togglePlaySound() async {
    final next = !state.playingSound;
    state = state.copyWith(playingSound: next);
    await _service.setPlaySound(next);
  }

  Future<void> toggleLostMode(bool enabled) async {
    state = state.copyWith(lostMode: enabled);
    await _service.setLostMode(enabled);
  }

  Future<void> restartWatch() async {
    state = state.copyWith(isSyncing: true, syncProgress: 0.3);
    await _service.restartWatch();
    state = state.copyWith(
      isSyncing: false,
      syncProgress: 1.0,
      lastSyncedText: 'Restarted just now',
    );
  }

  Future<void> startFirmwareUpdate() async {
    if (state.batteryPercent < 50) return;
    final service = _service;
    try {
      await service.startUpdate((stage, progress) {
        state = state.copyWith(
          update: state.update.copyWith(
            stage: stage,
            progress: progress,
            clearError: true,
          ),
        );
      });
      if (service is MockWatchService) {
        service.simulateUpdateFailure = false;
      }
      state = state.copyWith(
        firmware: state.update.version,
        update: state.update.copyWith(
          available: false,
          stage: UpdateStage.completed,
          progress: 1.0,
          clearError: true,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        update: state.update.copyWith(
          stage: UpdateStage.failed,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> unpairWatch() async {
    await _service.unpairWatch();
    await _prefs.clear();
    state = WatchState.initial();
  }

  // Debug state triggers (opened via long-press on Home avatar)
  void debugToggleDisconnected() {
    state = state.copyWith(isConnected: !state.isConnected);
  }

  void debugTriggerSyncing() {
    syncNow();
  }

  void debugToggleLowBattery() {
    final next = state.batteryPercent < 20 ? 78 : 14;
    state = state.copyWith(batteryPercent: next);
  }

  void debugTriggerUpdateFailed() {
    final service = _service;
    if (service is MockWatchService) {
      service.simulateUpdateFailure = true;
    }
    state = state.copyWith(
      update: state.update.copyWith(
        available: true,
        stage: UpdateStage.failed,
        progress: 0.45,
        errorMessage: 'Connection dropped while downloading package.',
      ),
    );
  }

  void debugToggleEmptyApps() {
    state = state.copyWith(forceEmptyApps: !state.forceEmptyApps);
  }
}

final watchControllerProvider =
    NotifierProvider<WatchController, WatchState>(WatchController.new);
