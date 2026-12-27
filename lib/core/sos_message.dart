import 'models.dart';

enum SosKind {
  /// Something is wrong.
  help,

  /// The alert is over.
  safe,

  /// A regular Get Home Safe update.
  onMyWay,

  /// The Get Home Safe trip is over.
  arrived,
}

/// A position older than this is described as old, so nobody rushes to a place
/// that was left long ago.
const _stillFresh = Duration(minutes: 2);

/// Writes the text message. It sticks to plain characters, because one emoji
/// more than halves how much fits in a single SMS.
String sosMessage(SosKind kind, Place? place, {DateTime? now}) {
  final opening = switch (kind) {
    SosKind.help => 'SOS! I need help right now.',
    SosKind.safe => 'I am safe now. Thank you for looking out for me.',
    SosKind.onMyWay => 'I am on my way home.',
    SosKind.arrived => 'I got home safe.',
  };
  if (kind == SosKind.arrived) return opening;
  if (place == null) {
    return kind == SosKind.safe
        ? opening
        : '$opening My phone could not find my location, please call me.';
  }

  final age = (now ?? DateTime.now()).difference(place.at);
  final label = age <= _stillFresh
      ? 'I am here:'
      : 'I was here ${_describe(age)} ago:';
  return '$opening $label ${place.mapLink}';
}

String _describe(Duration age) {
  if (age.inMinutes < 60) return '${age.inMinutes} minutes';
  if (age.inHours < 24) {
    return age.inHours == 1 ? '1 hour' : '${age.inHours} hours';
  }
  return age.inDays == 1 ? '1 day' : '${age.inDays} days';
}
