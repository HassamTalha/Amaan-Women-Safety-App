import 'location_finder.dart';
import 'models.dart';
import 'sms_gateway.dart';
import 'sos_message.dart';

/// What happened to one round of messages.
class SosReport {
  const SosReport({
    required this.contacts,
    required this.failed,
    required this.hasLocation,
  });

  final List<SosContact> contacts;

  /// Who was not reached, with the reason.
  final Map<SosContact, String> failed;
  final bool hasLocation;

  int get sentCount => contacts.length - failed.length;
  bool get reachedSomeone => sentCount > 0;
}

/// Finds the phone, writes the message and sends it. Used by the app and by the
/// background service alike, so an SOS behaves the same wherever it starts.
class SosService {
  SosService({SmsGateway? gateway, this.finder = const LocationFinder()})
    : gateway = gateway ?? SmsGateway();

  final SmsGateway gateway;
  final LocationFinder finder;

  Future<SosReport> send(SosKind kind, List<SosContact> contacts) async {
    if (contacts.isEmpty) {
      return const SosReport(contacts: [], failed: {}, hasLocation: false);
    }
    final place = kind == SosKind.arrived ? null : await finder.find();
    final failed = await gateway.send(contacts, sosMessage(kind, place));
    return SosReport(
      contacts: contacts,
      failed: failed,
      hasLocation: place != null,
    );
  }
}
