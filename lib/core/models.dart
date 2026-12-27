import 'dart:convert';

/// Someone who gets a text when help is needed.
class SosContact {
  const SosContact({required this.name, required this.phone});

  factory SosContact.fromJson(Map<String, dynamic> json) =>
      SosContact(name: json['name'] as String, phone: json['phone'] as String);

  final String name;
  final String phone;

  Map<String, String> toJson() => {'name': name, 'phone': phone};

  static String encodeList(List<SosContact> contacts) =>
      jsonEncode([for (final contact in contacts) contact.toJson()]);

  static List<SosContact> decodeList(String? source) {
    if (source == null) return [];
    return [
      for (final item in jsonDecode(source) as List)
        SosContact.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is SosContact && other.name == name && other.phone == phone;

  @override
  int get hashCode => Object.hash(name, phone);
}

/// A position and the moment the phone measured it.
class Place {
  const Place({
    required this.latitude,
    required this.longitude,
    required this.at,
  });

  final double latitude;
  final double longitude;
  final DateTime at;

  String get mapLink =>
      'https://maps.google.com/?q=${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';
}

/// A Get Home Safe trip: one contact gets the location again and again.
class Journey {
  const Journey({
    required this.contact,
    required this.every,
    required this.nextUpdate,
  });

  factory Journey.fromJson(Map<String, dynamic> json) => Journey(
    contact: SosContact.fromJson(json['contact'] as Map<String, dynamic>),
    every: Duration(minutes: json['minutes'] as int),
    nextUpdate: DateTime.fromMillisecondsSinceEpoch(json['next'] as int),
  );

  final SosContact contact;
  final Duration every;
  final DateTime nextUpdate;

  Journey next(DateTime now) =>
      Journey(contact: contact, every: every, nextUpdate: now.add(every));

  Map<String, dynamic> toJson() => {
    'contact': contact.toJson(),
    'minutes': every.inMinutes,
    'next': nextUpdate.millisecondsSinceEpoch,
  };
}

/// How hard the phone has to be shaken, in multiples of gravity.
enum ShakeStrength {
  light('Light', 2.2),
  normal('Normal', 2.8),
  hard('Hard', 3.6);

  const ShakeStrength(this.label, this.force);

  final String label;
  final double force;
}
