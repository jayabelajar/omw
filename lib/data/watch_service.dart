import 'models.dart';

abstract class WatchService {
  Future<void> pairWatch({String? manualCode});
  Future<void> syncWatch(void Function(double progress) onProgress);
  Future<void> restartWatch();
  Future<void> unpairWatch();
  Future<void> setWatchFace(WatchFaceConfig face);
  Future<void> toggleApp(String appId, bool enabled);
  Future<void> installApp(String appId, void Function(double progress) onProgress);
  Future<void> uninstallApp(String appId);
  Future<void> setSilentMode(bool enabled);
  Future<void> setPlaySound(bool playing);
  Future<void> setLostMode(bool enabled);
  Future<void> startUpdate(
    void Function(UpdateStage stage, double progress) onProgress,
  );
}
