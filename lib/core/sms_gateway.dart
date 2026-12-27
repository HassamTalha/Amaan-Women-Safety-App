import 'dart:io';

import 'package:amaan_sms/amaan_sms.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';

/// Gets a text message to a list of people.
abstract class SmsGateway {
  factory SmsGateway() => Platform.isAndroid
      ? const DirectSmsGateway()
      : const ComposerSmsGateway();

  /// Whether messages go out without the person pressing Send. Apple does not
  /// allow that, so on an iPhone this is false.
  bool get isAutomatic;

  /// Sends [text] to everyone and returns who could not be reached, and why.
  Future<Map<SosContact, String>> send(List<SosContact> contacts, String text);
}

/// Android: sends straight away, even with the screen locked.
class DirectSmsGateway implements SmsGateway {
  const DirectSmsGateway([this._sms = const AmaanSms()]);

  final AmaanSms _sms;

  @override
  bool get isAutomatic => true;

  @override
  Future<Map<SosContact, String>> send(
    List<SosContact> contacts,
    String text,
  ) async {
    final failed = <SosContact, String>{};
    await Future.wait([
      for (final contact in contacts)
        _sms
            .send(to: contact.phone, text: text)
            .catchError(
              (Object error) => failed[contact] = _explain(error),
              test: (error) => error is SmsException,
            ),
    ]);
    return failed;
  }

  String _explain(Object error) => switch ((error as SmsException).reason) {
    SmsFailure.noPermission => 'Not sent: Amaan may not send texts',
    SmsFailure.noService => 'Not sent: no mobile signal',
    SmsFailure.airplaneMode => 'Not sent: airplane mode is on',
    SmsFailure.notSupported => 'Not sent: this device cannot send texts',
    SmsFailure.badNumber => 'Not sent: the number is not valid',
    SmsFailure.timedOut =>
      'Not confirmed: the phone did not say if it was sent',
    SmsFailure.unknown => 'Not sent: something went wrong',
  };
}

/// iPhone: opens Messages with everything filled in. One tap on Send remains.
class ComposerSmsGateway implements SmsGateway {
  const ComposerSmsGateway();

  @override
  bool get isAutomatic => false;

  @override
  Future<Map<SosContact, String>> send(
    List<SosContact> contacts,
    String text,
  ) async {
    final numbers = contacts.map((contact) => contact.phone).join(',');
    final link =
        'sms:/open?addresses=$numbers&body=${Uri.encodeComponent(text)}';
    final opened = await launchUrl(Uri.parse(link));
    if (opened) return {};
    return {
      for (final contact in contacts)
        contact: 'Not sent: Messages could not be opened',
    };
  }
}
