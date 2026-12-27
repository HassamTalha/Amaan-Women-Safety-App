import 'package:flutter/services.dart';

/// Why a text message did not leave the phone.
enum SmsFailure {
  noPermission,
  noService,
  airplaneMode,
  notSupported,
  badNumber,
  timedOut,
  unknown,
}

class SmsException implements Exception {
  const SmsException(this.reason);

  final SmsFailure reason;

  @override
  String toString() => 'SmsException(${reason.name})';
}

/// Sends text messages on Android, including from a background isolate.
class AmaanSms {
  const AmaanSms();

  static const _channel = MethodChannel('com.hassamtalha.amaan_sms');

  /// Whether this device can send text messages at all.
  Future<bool> canSend() async =>
      await _channel.invokeMethod<bool>('canSend') ?? false;

  /// The country of the mobile network the phone is on, else of its SIM card.
  /// Works offline and needs no permission. Null without a SIM card.
  Future<String?> networkCountry() =>
      _channel.invokeMethod<String>('networkCountry');

  /// Completes when the phone reports the message as sent.
  /// Throws [SmsException] if any part of it failed.
  Future<void> send({required String to, required String text}) async {
    try {
      await _channel.invokeMethod<void>('send', {'to': to, 'text': text});
    } on PlatformException catch (error) {
      throw SmsException(
        SmsFailure.values.asNameMap()[error.code] ?? SmsFailure.unknown,
      );
    }
  }
}
