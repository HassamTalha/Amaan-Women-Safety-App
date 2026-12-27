import 'package:amaan/core/links.dart';
import 'package:flutter/foundation.dart';
import 'package:amaan/core/emergency_numbers.dart';
import 'package:amaan/core/models.dart';
import 'package:amaan/core/phone_number.dart';
import 'package:amaan/core/shake_detector.dart';
import 'package:amaan/core/sos_message.dart';
import 'package:amaan/core/sos_service.dart';
import 'package:amaan/core/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('SOS message', () {
    final now = DateTime(2026, 12, 27, 21);
    Place place(Duration age) =>
        Place(latitude: -12.4634, longitude: 130.8456, at: now.subtract(age));

    test('has a map link and fits in one text', () {
      final text = sosMessage(SosKind.help, place(Duration.zero), now: now);
      expect(
        text,
        contains('https://maps.google.com/?q=-12.463400,130.845600'),
      );
      expect(text.length, lessThanOrEqualTo(160));
    });

    test('says so when the location is old', () {
      final text = sosMessage(
        SosKind.help,
        place(const Duration(hours: 3)),
        now: now,
      );
      expect(text, contains('I was here 3 hours ago'));
    });

    test('still asks for help without a location', () {
      expect(sosMessage(SosKind.help, null), contains('please call me'));
    });

    test('uses only plain characters, whatever the kind', () {
      for (final kind in SosKind.values) {
        for (final where in [null, place(Duration.zero)]) {
          final text = sosMessage(kind, where, now: now);
          expect(text.codeUnits.every((unit) => unit < 128), isTrue);
        }
      }
    });
  });

  group('SOS service', () {
    test('texts the number itself, not the name with it', () async {
      final gateway = FakeGateway();
      final sos = SosService(gateway: gateway, finder: FakeFinder());
      final report = await sos.send(SosKind.help, [ayesha, maria]);
      expect(gateway.sent.map((text) => text.$1), [ayesha.phone, maria.phone]);
      expect(report.sentCount, 2);
    });

    test('one unreachable person does not stop the others', () async {
      final gateway = FakeGateway()
        ..unreachable[ayesha] = 'Not sent: no mobile signal';
      final sos = SosService(gateway: gateway, finder: FakeFinder());
      final report = await sos.send(SosKind.help, [ayesha, maria]);
      expect(report.reachedSomeone, isTrue);
      expect(report.failed, {ayesha: 'Not sent: no mobile signal'});
      expect(gateway.sent.single.$1, maria.phone);
    });
  });

  group('Phone numbers', () {
    test('keep local numbers local in every country', () {
      expect(cleanPhoneNumber('0300 123-4567'), '03001234567');
      expect(cleanPhoneNumber('0412 345 678'), '0412345678');
    });

    test('understand both ways to write a country code', () {
      expect(cleanPhoneNumber('+92 (300) 1234567'), '+923001234567');
      expect(cleanPhoneNumber('0061 412 345 678'), '+61412345678');
    });

    test('refuse what cannot be dialled', () {
      expect(cleanPhoneNumber('Ayesha'), isNull);
      expect(cleanPhoneNumber(''), isNull);
      expect(cleanPhoneNumber('1234567890123456'), isNull);
    });

    test('recognise the same person', () {
      expect(isSamePhone('0300 1234567', '+923001234567'), isTrue);
      expect(isSamePhone('0300 1234567', '0300 1234568'), isFalse);
    });
  });

  group('Shake detector', () {
    final start = DateTime(2026);
    const g = 9.80665;

    /// Feeds a reading every 20 ms and counts the detections.
    int detections(double Function(int ms) force, {int seconds = 3}) {
      final detector = ShakeDetector(force: ShakeStrength.normal.force);
      var count = 0;
      for (var ms = 0; ms < seconds * 1000; ms += 20) {
        final at = start.add(Duration(milliseconds: ms));
        if (detector.add(0, 0, force(ms) * g, at)) count++;
      }
      return count;
    }

    test('fires once for one hard shake', () {
      expect(detections((ms) => ms % 200 < 60 ? 3.5 : 0.5), 1);
    });

    test('ignores a phone that is dropped', () {
      expect(detections((ms) => ms >= 500 && ms < 560 ? 12 : 1), 0);
    });

    test('ignores running', () {
      expect(detections((ms) => ms % 350 < 60 ? 2.3 : 0.8, seconds: 60), 0);
    });

    test('can fire again after its rest', () {
      expect(detections((ms) => ms % 200 < 60 ? 3.5 : 0.5, seconds: 20), 2);
    });
  });

  group('Emergency numbers', () {
    test('follow the country', () {
      expect(findCountry('au')!.police, '000');
      expect(findCountry('PK')!.ambulance, '1122');
      expect(findCountry('AE')!.fire, '997');
      expect(findCountry('IN')!.helpline!.number, '181');
    });

    test('admit it when a country is not known', () {
      expect(findCountry('ZZ'), isNull);
      expect(findCountry(null), isNull);
    });

    test('are all short, dialable and unique per country', () {
      expect(countries.length, greaterThan(200));
      expect({for (final c in countries) c.code}.length, countries.length);
      for (final country in countries) {
        for (final number in [
          country.police,
          country.ambulance,
          country.fire,
        ]) {
          expect(number, matches(r'^\d{2,5}$'), reason: country.name);
        }
      }
    });
  });

  group('Store', () {
    setUp(usePhoneMemory);

    test('keeps a PIN that starts with zero', () async {
      await Store().setPin('0412');
      expect(await Store().pin, '0412');
    });

    test('a second copy sees changes at once, as the service must', () async {
      final app = Store();
      final service = Store();
      expect(await service.safeShake, isFalse);
      await app.setSafeShake(true);
      await app.setContacts([ayesha]);
      expect(await service.safeShake, isTrue);
      expect(await service.contacts, [ayesha]);
    });

    test('brings a trip back unchanged', () async {
      final journey = Journey(
        contact: maria,
        every: const Duration(minutes: 15),
        nextUpdate: DateTime(2026, 12, 27, 21),
      );
      await Store().setJourney(journey);
      expect((await Store().journey)!.toJson(), journey.toJson());
      await Store().setJourney(null);
      expect(await Store().journey, isNull);
    });
  });

  test('looks for safe places in a map app the phone has', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(nearbyLink('police station').host, 'maps.apple.com');
    expect(nearbyLink('police station').queryParameters['q'], 'police station');
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(nearbyLink('hospital').host, 'www.google.com');
  });
}
