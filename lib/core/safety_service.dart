import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

import 'models.dart';
import 'safe_audio.dart';
import 'shake_detector.dart';
import 'sos_message.dart';
import 'sos_service.dart';
import 'store.dart';

/// The part of Amaan that keeps working when the app is closed. Android only:
/// iPhones do not let an app listen for shakes or send texts by itself.
///
/// How it fits together:
///
///  * The app writes what it wants into [Store], then calls [sync].
///  * [sync] starts, updates or stops one Android foreground service.
///  * That service runs [SafetyTask] in its own isolate. It reads the same
///    store, listens for shakes, sends Get Home Safe updates and records.
///  * When something happens there, it tells the app to read the store again.
///
/// A foreground service always shows a notification. That is an Android rule,
/// and it is also fair: you can see that Amaan is listening.
class SafetyService {
  SafetyService(this._store);

  final Store _store;

  static const _reload = 'reload';
  static const _sosButton = NotificationButton(id: 'sos', text: 'SEND SOS');

  static bool get isSupported => Platform.isAndroid;

  static void init() {
    if (!isSupported) return;
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'safety',
        channelName: 'Protection',
        channelDescription: 'Shows while Amaan is looking out for you.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(15000),
      ),
    );
  }

  /// Makes the service match the store. The app must be on screen, and location
  /// must be allowed, or Android refuses to start it.
  Future<void> sync({bool restart = false}) async {
    if (!isSupported) return;
    final needed =
        await _store.safeShake ||
        await _store.journey != null ||
        (await _store.safeAudio && await _store.sosSince != null);
    final running = await FlutterForegroundTask.isRunningService;

    if (running && (restart || !needed)) {
      await FlutterForegroundTask.stopService();
    } else if (running) {
      return FlutterForegroundTask.sendDataToTask(_reload);
    }
    if (!needed) return;

    final result = await FlutterForegroundTask.startService(
      serviceTypes: [
        ForegroundServiceTypes.location,
        // Android only lets a hidden app record if this was asked for up front.
        if (await _store.safeAudio) ForegroundServiceTypes.microphone,
      ],
      notificationTitle: 'Amaan is looking out for you',
      notificationText: 'Getting ready',
      notificationButtons: [_sosButton],
      notificationIcon: const NotificationIcon(
        metaDataName: 'com.hassamtalha.amaan.NOTIFICATION_ICON',
      ),
      callback: safetyServiceMain,
    );
    if (result case ServiceRequestFailure(:final error)) {
      throw StateError('The background service did not start: $error');
    }
  }
}

@pragma('vm:entry-point')
void safetyServiceMain() => FlutterForegroundTask.setTaskHandler(SafetyTask());

/// Runs inside the service's own isolate.
class SafetyTask extends TaskHandler {
  final _store = Store();
  final _sos = SosService();
  final _audio = SafeAudio();
  StreamSubscription<AccelerometerEvent>? _shakes;

  // Two flags, so that a routine update can never hold back a call for help.
  bool _sendingHelp = false;
  bool _sendingUpdate = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) => _apply();

  @override
  void onReceiveData(Object data) => _apply();

  @override
  void onNotificationButtonPressed(String id) => _sendHelp();

  @override
  void onRepeatEvent(DateTime timestamp) => _updateJourney();

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _shakes?.cancel();
    await _audio.stop();
  }

  /// Reads the store and turns each part on or off to match.
  Future<void> _apply() async {
    await _shakes?.cancel();
    _shakes = null;
    if (await _store.safeShake) {
      final detector = ShakeDetector(force: (await _store.shakeStrength).force);
      _shakes =
          accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
              .listen((event) {
                if (detector.add(event.x, event.y, event.z, DateTime.now())) {
                  _sendHelp();
                }
              });
    }
    await _matchRecording();
    await _showStatus();
    await _updateJourney();
  }

  Future<void> _matchRecording() async {
    final wanted = await _store.safeAudio && await _store.sosSince != null;
    if (!wanted) return _audio.stop();
    try {
      await _audio.start();
    } on Exception {
      // The alert matters more than the recording, so carry on without it.
      await _audio.stop();
    }
  }

  Future<void> _sendHelp() async {
    if (_sendingHelp) return;
    _sendingHelp = true;
    try {
      // One long buzz says "I felt that", without a sound.
      unawaited(Vibration.vibrate(duration: 800));
      final report = await _sos.send(SosKind.help, await _store.contacts);
      if (report.reachedSomeone) {
        await _store.setSosSince(DateTime.now());
        await _matchRecording();
        await _showStatus();
      } else {
        await _notify(
          report.contacts.isEmpty
              ? 'No SOS sent: you have no SOS contacts yet'
              : report.failed.values.first,
        );
      }
      FlutterForegroundTask.sendDataToMain('changed');
    } finally {
      _sendingHelp = false;
    }
  }

  Future<void> _updateJourney() async {
    final journey = await _store.journey;
    final now = DateTime.now();
    if (journey == null || _sendingUpdate) return;
    if (now.isBefore(journey.nextUpdate)) return;
    _sendingUpdate = true;
    try {
      // Move the next update on first, so a failed text is not retried every
      // few seconds until the credit is gone.
      await _store.setJourney(journey.next(now));
      await _sos.send(SosKind.onMyWay, [journey.contact]);
      await _showStatus();
      FlutterForegroundTask.sendDataToMain('changed');
    } finally {
      _sendingUpdate = false;
    }
  }

  Future<void> _showStatus() async {
    final since = await _store.sosSince;
    final journey = await _store.journey;
    await _notify(switch ((since, journey)) {
      (final DateTime since, _) =>
        'SOS sent at ${clock(since)}. Open Amaan when you are safe.',
      (_, final Journey journey) =>
        '${journey.contact.name} gets your next location at ${clock(journey.nextUpdate)}',
      _ => 'Shake your phone hard to send an SOS',
    });
  }

  Future<void> _notify(String text) => FlutterForegroundTask.updateService(
    notificationTitle: 'Amaan is looking out for you',
    notificationText: text,
  );
}

String clock(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
