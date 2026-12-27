<h1 align="center"><img height="36" src="assets/logo.png" alt=""> Amaan</h1>
<p align="center"><b>You deserve to be safe!</b><br>
A free women's safety app. One tap, or a hard shake with the screen off, tells the people you trust that you need help and where you are.</p>

<p align="center"><img src="docs/screens.webp" alt="Amaan's home screen, SOS countdown, Get Home Safe, settings and fake call"></p>

## What it does

| | |
|---|---|
| **SOS** | Tap the button, and after a five second countdown your contacts get a text with a map link. You see who it reached. A PIN is needed to end it. |
| **Safe Shake** | Shake the phone hard to send the SOS. Works with the app closed and the screen off. |
| **Get Home Safe** | One person gets your location every 5, 15 or 30 minutes until you say you are home. |
| **Safe Audio** | Records sound during an SOS. Recordings stay on the phone until you share or delete them. |
| **Emergency numbers** | Police, ambulance and fire for more than 200 countries. The app follows the country you are in, also when you travel. |
| **Fake call** | Your phone rings, so you have a reason to leave. |
| **Safe places** | Finds the nearest police station, hospital, pharmacy or bus stop. |

There is no account, no server, no tracking and no adverts.

### Android and iPhone

Apple does not let an app send texts or listen for a shake in the background. On an iPhone, Amaan opens
Messages with the text and everyone's number filled in, and you press Send.

| | Android | iPhone |
|---|---|---|
| SOS text | Sent for you | You press Send |
| Safe Shake | Yes | No |
| Get Home Safe | Repeats by itself | One message at a time |
| Everything else | Yes | Yes |

### Please know its limits

Amaan needs a charged phone with a mobile signal, and texts cost what your plan charges. Some phone makers
stop background apps to save battery: [dontkillmyapp.com](https://dontkillmyapp.com) shows how to allow
Amaan. After the phone restarts, open Amaan once to turn Safe Shake back on. If you can call the police, call them.

## <img height="28" src="docs/v1/logo.webp" alt=""> Where it started: V1 (2021)

The first version, made for Hackfair 2.0. Phone numbers in the pictures are blurred.

<p align="center"><img src="docs/v1/1.webp" alt="Amaan V1: start screen, settings and home screen"></p>

<p align="center"><img src="docs/v1/2.webp" alt="Amaan V1: PIN, home screen, start screen, settings and SOS contacts"></p>

<p align="center"><img src="docs/v1/3.webp" alt="Amaan V1: start screen, home screen, police helpline and PIN"></p>

<p align="center"><img src="docs/v1/4.webp" alt="Amaan V1: nearby hospitals, police helpline, home screen, settings and PIN"></p>

## Build it yourself

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer, and Android Studio or Xcode.

```bash
git clone https://github.com/HassamTalha/Amaan-Women-Safety-App.git
cd Amaan-Women-Safety-App
flutter pub get
flutter run
```

To make an APK you can copy to a phone:

```bash
flutter build apk --release
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. It is signed with your debug key, which is fine
for testing. [Use your own key](https://docs.flutter.dev/deployment/android#sign-the-app) before you share it.

To try the SOS on an emulator without texting anyone:

```bash
adb emu geo fix 130.8456 -12.4634
```

Then send an SOS to a made-up contact. The emulator accepts the text, but it goes nowhere.

## How it works

```
lib/core/       what the app does: no screens in here
lib/screens/    one file per screen
lib/widgets/    parts that screens share
packages/amaan_sms/   our own small Android plugin that sends the texts
```

- [`safety_service.dart`](lib/core/safety_service.dart) runs in an Android foreground service, in its own
  isolate. The app and the service share no memory, so both read and write the same small store on the phone.
- [`shake_detector.dart`](lib/core/shake_detector.dart) wants four hard jolts within two seconds, so
  that one knock, a drop or a run does not count as a shake. How hard is up to you, in the settings.
- [`amaan_sms`](packages/amaan_sms) uses Android's own `SmsManager`, and works with no screen open.
- [`emergency_numbers.dart`](lib/core/emergency_numbers.dart) holds the numbers, checked against
  [Wikipedia's list](https://en.wikipedia.org/wiki/List_of_emergency_telephone_numbers) and Google's
  [libphonenumber](https://github.com/google/libphonenumber). For a country that is not in the list, the app
  shows 112 and says that it is not sure.

Run the tests with `flutter test`.

**Google Play:** the store only allows `SEND_SMS` for a few kinds of apps, so read its
[SMS policy](https://support.google.com/googleplay/android-developer/answer/10208820) before you publish.

## Help out

Fixes and ideas are welcome. Good first steps: correct an emergency number (please link an official source),
add a women's helpline for your country, or translate the app.

## The team

Amaan began as a Hackfair 2.0 project by the Google Developer Student Club at COMSATS University Islamabad in
2021: Kanwal Tanveer, Fatima, Mahnoor, Wadood Jamal, Shahzaneer, Zuwanish, Aftab, M. Hamza and
[Hassam Talha](https://github.com/HassamTalha). It was rebuilt for current phones in December 2026. The 2021
code is still here under the tag [`v1.0-hackfair-2021`](../../tree/v1.0-hackfair-2021).

The [Poppins](https://github.com/itfoundry/Poppins) font is used under the
[SIL Open Font License](fonts/OFL.txt).
