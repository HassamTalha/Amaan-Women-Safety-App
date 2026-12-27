import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Everything Amaan remembers. It all stays on the phone.
///
/// The app and its background service run in separate isolates, which share no
/// memory. This uses the preferences API that has no cache, so each side always
/// reads what the other one wrote last.
class Store {
  Store([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  Future<bool> get welcomed async => await _prefs.getBool('welcomed') ?? false;
  Future<void> setWelcomed() => _prefs.setBool('welcomed', true);

  Future<List<SosContact>> get contacts async =>
      SosContact.decodeList(await _prefs.getString('contacts'));
  Future<void> setContacts(List<SosContact> contacts) =>
      _prefs.setString('contacts', SosContact.encodeList(contacts));

  /// Kept as text, so that a PIN such as 0412 does not lose its first digit.
  Future<String?> get pin => _prefs.getString('pin');
  Future<void> setPin(String pin) => _prefs.setString('pin', pin);

  /// Null means: follow the phone.
  Future<String?> get country => _prefs.getString('country');
  Future<void> setCountry(String? code) => code == null
      ? _prefs.remove('country')
      : _prefs.setString('country', code);

  /// The last country the phone was found in. Shown until the next answer, which
  /// can take seconds, or never come without internet.
  Future<String?> get lastCountry => _prefs.getString('lastCountry');
  Future<void> setLastCountry(String code) =>
      _prefs.setString('lastCountry', code);

  Future<bool> get safeShake async =>
      await _prefs.getBool('safeShake') ?? false;
  Future<void> setSafeShake(bool on) => _prefs.setBool('safeShake', on);

  Future<ShakeStrength> get shakeStrength async =>
      ShakeStrength.values.asNameMap()[await _prefs.getString('strength')] ??
      ShakeStrength.normal;
  Future<void> setShakeStrength(ShakeStrength strength) =>
      _prefs.setString('strength', strength.name);

  Future<bool> get safeAudio async =>
      await _prefs.getBool('safeAudio') ?? false;
  Future<void> setSafeAudio(bool on) => _prefs.setBool('safeAudio', on);

  Future<String> get callerName async =>
      await _prefs.getString('callerName') ?? 'Mum';
  Future<void> setCallerName(String name) =>
      _prefs.setString('callerName', name);

  /// When the running SOS was sent, or null if there is none.
  Future<DateTime?> get sosSince async {
    final millis = await _prefs.getInt('sosSince');
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setSosSince(DateTime? since) => since == null
      ? _prefs.remove('sosSince')
      : _prefs.setInt('sosSince', since.millisecondsSinceEpoch);

  Future<Journey?> get journey async {
    final source = await _prefs.getString('journey');
    if (source == null) return null;
    return Journey.fromJson(jsonDecode(source) as Map<String, dynamic>);
  }

  Future<void> setJourney(Journey? journey) => journey == null
      ? _prefs.remove('journey')
      : _prefs.setString('journey', jsonEncode(journey.toJson()));
}
