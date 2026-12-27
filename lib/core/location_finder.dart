import 'package:geolocator/geolocator.dart';

import 'models.dart';

/// Finds where the phone is, without ever holding up an alert for long.
class LocationFinder {
  const LocationFinder();

  static const _patience = Duration(seconds: 8);
  static const _recent = Duration(minutes: 1);

  /// The best position available: a fresh one, else the last known one, else
  /// null. It never throws, because an SOS without a map still has to go out.
  Future<Place?> find() async {
    final last = await _lastKnown();
    if (last != null && DateTime.now().difference(last.at) < _recent) {
      return last;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _patience),
      );
      return _place(position);
    } on Exception {
      return last;
    }
  }

  Future<Place?> _lastKnown() async {
    try {
      final position = await Geolocator.getLastKnownPosition();
      return position == null ? null : _place(position);
    } on Exception {
      return null;
    }
  }

  Place _place(Position position) => Place(
    latitude: position.latitude,
    longitude: position.longitude,
    at: position.timestamp,
  );
}
