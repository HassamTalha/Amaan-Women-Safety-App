import 'dart:math';

/// Decides whether a stream of accelerometer readings is a call for help.
///
/// One hard knock is not enough: a phone dropped on a table easily passes 3 g.
/// It takes [jolts] separate jolts within [window], which is what a hand
/// shaking a phone looks like, and walking or running does not.
class ShakeDetector {
  ShakeDetector({
    required this.force,
    this.jolts = 4,
    this.window = const Duration(milliseconds: 2000),
    this.rest = const Duration(seconds: 15),
  });

  static const _gravity = 9.80665;
  static const _joltGap = Duration(milliseconds: 120);

  /// Needed strength in multiples of gravity. A phone lying still reads 1.
  final double force;
  final int jolts;
  final Duration window;

  /// How long to stay quiet after a detection, so one shake sends one alert.
  final Duration rest;

  final List<DateTime> _recent = [];
  DateTime? _firedAt;

  /// Feeds one reading in m/s². Returns true when it completes a shake.
  bool add(double x, double y, double z, DateTime at) {
    final firedAt = _firedAt;
    if (firedAt != null && at.difference(firedAt) < rest) return false;
    if (sqrt(x * x + y * y + z * z) / _gravity < force) return false;
    if (_recent.isNotEmpty && at.difference(_recent.last) < _joltGap) {
      return false;
    }

    _recent
      ..removeWhere((jolt) => at.difference(jolt) > window)
      ..add(at);
    if (_recent.length < jolts) return false;
    _recent.clear();
    _firedAt = at;
    return true;
  }
}
