import 'models.dart';

/// Turns what a person typed, or what the phonebook holds, into something that
/// can be dialled. Returns null when it cannot be a phone number.
///
/// Local numbers stay local. The phone's own network knows how to reach them,
/// and guessing a country code would send the alert to a stranger.
String? cleanPhoneNumber(String input) {
  final trimmed = input.trim();
  var digits = trimmed.replaceAll(RegExp('[^0-9]'), '');
  final international = trimmed.startsWith('+') || digits.startsWith('00');
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.length < 3 || digits.length > 15) return null;
  return international ? '+$digits' : digits;
}

/// Whether two numbers are written differently but reach the same person, such
/// as 0300 1234567 and +92 300 1234567.
bool isSamePhone(String a, String b) {
  String tail(String phone) {
    final digits = phone.replaceAll(RegExp('[^0-9]'), '');
    return digits.length > 9 ? digits.substring(digits.length - 9) : digits;
  }

  return tail(a) == tail(b);
}

bool isSameContact(SosContact a, SosContact b) => isSamePhone(a.phone, b.phone);
