import 'package:amaan/core/app_controller.dart';
import 'package:amaan/core/location_finder.dart';
import 'package:amaan/core/models.dart';
import 'package:amaan/core/sms_gateway.dart';
import 'package:amaan/core/sos_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const ayesha = SosContact(name: 'Ayesha', phone: '03001234567');
const maria = SosContact(name: 'Maria', phone: '+61400000000');

/// Remembers what would have been texted.
class FakeGateway implements SmsGateway {
  final sent = <(String, String)>[];
  final unreachable = <SosContact, String>{};

  @override
  bool get isAutomatic => true;

  @override
  Future<Map<SosContact, String>> send(
    List<SosContact> contacts,
    String text,
  ) async {
    for (final contact in contacts) {
      if (!unreachable.containsKey(contact)) sent.add((contact.phone, text));
    }
    return {for (final contact in contacts) contact: ?unreachable[contact]};
  }
}

class FakeFinder implements LocationFinder {
  @override
  Future<Place?> find() async => null;
}

void usePhoneMemory() => SharedPreferencesAsyncPlatform.instance =
    InMemorySharedPreferencesAsync.empty();

/// Answers the permission plugins, so that the app under test may text and
/// locate, or may not.
void answerPermissions({required bool granted}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (call) async => granted ? 1 : 0,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator'),
    (call) async => granted ? 2 : 0,
  );
}

AppController fakeController(FakeGateway gateway, {String? country = 'AU'}) =>
    AppController(
      sos: SosService(gateway: gateway, finder: FakeFinder()),
      detect: () async => country,
    );
