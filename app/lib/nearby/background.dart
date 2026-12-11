import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Keeps the app alive with a notification while it broadcasts or listens,
/// which Android requires for the microphone and for audio with the screen off.
class Background {
  static bool _ready = false;

  static Future<void> start(String text, {required bool microphone}) async {
    if (!_ready) {
      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: 'in.radio.radio.nearby',
          channelName: 'Nearby radio',
          channelImportance: NotificationChannelImportance.LOW,
          priority: NotificationPriority.LOW,
        ),
        iosNotificationOptions: const IOSNotificationOptions(),
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.nothing(),
          allowWakeLock: true,
          allowWifiLock: true,
        ),
      );
      _ready = true;
    }
    if (await FlutterForegroundTask.checkNotificationPermission() !=
        NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
    final result = await FlutterForegroundTask.startService(
      serviceId: 7001,
      serviceTypes: [
        microphone
            ? ForegroundServiceTypes.microphone
            : ForegroundServiceTypes.mediaPlayback,
      ],
      notificationTitle: 'Radio',
      notificationText: text,
    );
    if (result is ServiceRequestFailure) throw result.error;
  }

  static Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }
}
