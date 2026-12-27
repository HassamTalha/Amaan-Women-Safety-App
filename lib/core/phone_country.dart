import 'dart:io';
import 'dart:ui';

import 'package:amaan_sms/amaan_sms.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Works out which country the phone is in, so the right emergency numbers show
/// without anyone choosing them, also while travelling.
///
/// 1. The mobile network. Works offline.
/// 2. The last known position. Used on iPhones and on tablets without a SIM.
///
/// Returns null when neither knows. The app then shows the last country it
/// found, or [regionInSettings] if there was none.
Future<String?> detectCountry() async =>
    await _fromNetwork() ?? await _fromPosition();

String? regionInSettings() => PlatformDispatcher.instance.locale.countryCode;

Future<String?> _fromNetwork() async {
  if (!Platform.isAndroid) return null;
  return const AmaanSms().networkCountry();
}

Future<String?> _fromPosition() async {
  try {
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return null;
    }
    final position = await Geolocator.getLastKnownPosition();
    if (position == null) return null;
    final places = await Geocoding()
        .placemarkFromCoordinates(position.latitude, position.longitude)
        .timeout(const Duration(seconds: 5));
    return places.firstOrNull?.isoCountryCode;
  } on Exception {
    // No internet, or no answer in time.
    return null;
  }
}
