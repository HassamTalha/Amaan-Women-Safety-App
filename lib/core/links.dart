import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the dialler with the number filled in. The person still presses call,
/// so a pocket or a child cannot ring the police.
Future<bool> openDialler(String number) =>
    launchUrl(Uri(scheme: 'tel', path: number));

/// Opens the phone's map app on places of one kind near the person.
Future<bool> openNearby(String kind) =>
    launchUrl(nearbyLink(kind), mode: LaunchMode.externalApplication);

/// Apple Maps comes with every iPhone. A Google Maps link would open a web page
/// there that first asks people to install an app.
Uri nearbyLink(String kind) => defaultTargetPlatform == TargetPlatform.iOS
    ? Uri.https('maps.apple.com', '/', {'q': kind})
    : Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '$kind near me',
      });

Future<bool> openPage(String link) =>
    launchUrl(Uri.parse(link), mode: LaunchMode.inAppBrowserView);
