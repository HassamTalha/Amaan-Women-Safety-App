import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'emergency_numbers.dart';
import 'models.dart';
import 'phone_country.dart';
import 'phone_number.dart';
import 'safe_audio.dart';
import 'safety_service.dart';
import 'sos_message.dart';
import 'sos_service.dart';
import 'store.dart';

/// Holds what the screens show and does what they ask for.
class AppController extends ChangeNotifier with WidgetsBindingObserver {
  AppController({Store? store, SosService? sos, this.detect = detectCountry})
    : store = store ?? Store(),
      sos = sos ?? SosService();

  final Store store;
  final SosService sos;
  final Future<String?> Function() detect;
  late final SafetyService _service = SafetyService(store);

  /// Used on iPhones, where the app itself records. On Android the background
  /// service does.
  final _audio = SafeAudio();

  bool welcomed = false;
  List<SosContact> contacts = [];
  String? pin;
  bool safeShake = false;
  ShakeStrength shakeStrength = ShakeStrength.normal;
  bool safeAudio = false;
  String callerName = '';
  DateTime? sosSince;
  Journey? journey;
  bool canText = false;
  bool canLocate = false;

  /// The country chosen by hand, or null to follow the phone.
  String? chosenCountry;
  String? detectedCountry;

  bool get sosActive => sosSince != null;
  bool get textsAreAutomatic => sos.gateway.isAutomatic;
  Country? get country => findCountry(chosenCountry ?? detectedCountry);

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    if (SafetyService.isSupported) {
      FlutterForegroundTask.addTaskDataCallback(_onServiceData);
    }
    await refresh();
    unawaited(_afterStart());
  }

  Future<void> _afterStart() async {
    // The phone may have restarted since last time, so bring protection back.
    if (canLocate) await _service.sync();
    await updateCountry();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    refresh();
    updateCountry();
  }

  void _onServiceData(Object data) => refresh();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (SafetyService.isSupported) {
      FlutterForegroundTask.removeTaskDataCallback(_onServiceData);
    }
    super.dispose();
  }

  Future<void> refresh() async {
    welcomed = await store.welcomed;
    contacts = await store.contacts;
    pin = await store.pin;
    safeShake = await store.safeShake;
    shakeStrength = await store.shakeStrength;
    safeAudio = await store.safeAudio;
    callerName = await store.callerName;
    sosSince = await store.sosSince;
    journey = await store.journey;
    chosenCountry = await store.country;
    detectedCountry ??= await store.lastCountry ?? regionInSettings();
    canText = !textsAreAutomatic || await Permission.sms.isGranted;
    canLocate = _allows(await Geolocator.checkPermission());
    notifyListeners();
  }

  Future<void> updateCountry() async {
    final found = await detect();
    if (found == null || found == detectedCountry) return;
    detectedCountry = found;
    notifyListeners();
    await store.setLastCountry(found);
  }

  Future<void> chooseCountry(String? code) async {
    await store.setCountry(code);
    await refresh();
  }

  Future<void> finishWelcome() async {
    await store.setWelcomed();
    await refresh();
  }

  // Permissions

  static bool _allows(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  Future<bool> askForTexts() async {
    if (!textsAreAutomatic) return true;
    final status = await Permission.sms.request();
    if (status.isPermanentlyDenied) await openAppSettings();
    await refresh();
    return canText;
  }

  Future<bool> askForLocation() async {
    final permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    }
    await refresh();
    unawaited(updateCountry());
    return canLocate;
  }

  /// What the background service needs before Android lets it run.
  Future<bool> _askForService() async {
    if (!await askForTexts() || !await askForLocation()) return false;
    await FlutterForegroundTask.requestNotificationPermission();
    return true;
  }

  // Contacts and PIN

  Future<void> addContacts(Iterable<SosContact> added) async {
    final all = [...contacts];
    for (final contact in added) {
      if (!all.any((known) => isSameContact(known, contact))) all.add(contact);
    }
    await store.setContacts(all);
    await refresh();
  }

  Future<void> removeContact(SosContact contact) async {
    await store.setContacts([...contacts]..remove(contact));
    await refresh();
  }

  Future<void> setPin(String pin) async {
    await store.setPin(pin);
    await refresh();
  }

  Future<void> setCallerName(String name) async {
    await store.setCallerName(name);
    await refresh();
  }

  // SOS

  Future<SosReport> sendSos() async {
    final report = await sos.send(SosKind.help, contacts);
    if (report.reachedSomeone) {
      await store.setSosSince(DateTime.now());
      await _afterSosChange();
    }
    return report;
  }

  Future<SosReport> endSos() async {
    // Ends here even if the "I am safe" text fails, or the app would be stuck.
    await store.setSosSince(null);
    await _afterSosChange();
    return sos.send(SosKind.safe, contacts);
  }

  Future<void> _afterSosChange() async {
    await refresh();
    if (SafetyService.isSupported) {
      if (canLocate) await _service.sync();
    } else if (sosActive && safeAudio) {
      await _audio.start();
    } else {
      await _audio.stop();
    }
  }

  // Protection

  /// Returns false when a permission it cannot work without was refused.
  Future<bool> setSafeShake(bool on) async {
    if (on && !await _askForService()) return false;
    await store.setSafeShake(on);
    await _service.sync();
    await refresh();
    return true;
  }

  Future<void> setShakeStrength(ShakeStrength strength) async {
    await store.setShakeStrength(strength);
    await _service.sync();
    await refresh();
  }

  Future<bool> setSafeAudio(bool on) async {
    if (on && !await SafeAudio.askPermission()) return false;
    await store.setSafeAudio(on);
    if (canLocate) await _service.sync(restart: true);
    await refresh();
    return true;
  }

  Future<bool> startJourney(SosContact contact, Duration every) async {
    if (!await _askForService()) return false;
    // Due now, so the first text goes out as soon as the service runs.
    await store.setJourney(
      Journey(contact: contact, every: every, nextUpdate: DateTime.now()),
    );
    await _service.sync();
    await refresh();
    return true;
  }

  Future<SosReport?> endJourney() async {
    final ended = journey;
    if (ended == null) return null;
    await store.setJourney(null);
    await _service.sync();
    await refresh();
    return sos.send(SosKind.arrived, [ended.contact]);
  }
}
