import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/app_controller.dart';
import '../core/emergency_numbers.dart';
import '../core/links.dart';
import '../core/safety_service.dart';
import '../theme.dart';
import '../widgets/journey_sheet.dart';
import '../widgets/tips_carousel.dart';
import 'add_contacts_screen.dart';
import 'fake_call_screen.dart';
import 'pin_screen.dart';
import 'settings_screen.dart';
import 'tips_screen.dart';

const _sayings = [
  ('Your presence', 'lights up the whole room'),
  ('We admire', 'your strong personality'),
  ('We will help you', 'in any way we can'),
  ('You are strong', 'and courageous'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenContacts});

  final VoidCallback onOpenContacts;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 72),
      children: [
        const _Greeting(),
        if (controller.sosActive) const _SosBanner(),
        const _SetupCard(),
        TipsCarousel(onOpen: (tip) => openPage(tip.link)),
        _Heading(
          'Emergency',
          action: 'Safety tips',
          onAction: () => _open(context, const TipsScreen()),
        ),
        const _EmergencyCards(),
        const _Heading('Find a safe place'),
        const _SafePlaces(),
        const SizedBox(height: 20),
        const _JourneyCard(),
        const SizedBox(height: 14),
        const _FakeCallCard(),
      ],
    );
  }
}

Future<void> _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

class _Greeting extends StatefulWidget {
  const _Greeting();

  @override
  State<_Greeting> createState() => _GreetingState();
}

class _GreetingState extends State<_Greeting> {
  int _index = DateTime.now().day % _sayings.length;

  @override
  Widget build(BuildContext context) {
    final (first, second) = _sayings[_index];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () =>
                  setState(() => _index = (_index + 1) % _sayings.length),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(first, style: const TextStyle(color: AmaanColors.quiet)),
                  Text(
                    second,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _open(context, const SettingsScreen()),
            icon: Image.asset('assets/settings.png', height: 26),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
      // Wraps onto a second line when the text is set very large.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class _SosBanner extends StatelessWidget {
  const _SosBanner();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AmaanColors.alarm,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SOS active since ${clock(controller.sosSince!)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              controller.safeAudio
                  ? 'Safe Audio is recording. Press "I am safe" when it is over.'
                  : 'Press "I am safe" below when it is over.',
            ),
          ],
        ),
      ),
    );
  }
}

/// Lists what is still missing before Amaan can help. Gone once all is done.
class _SetupCard extends StatelessWidget {
  const _SetupCard();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final steps = _missing(context, controller);
    if (steps.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Card(
        color: AmaanColors.blush,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Get Amaan ready',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              for (final (label, button, onPressed) in steps)
                Row(
                  children: [
                    Expanded(child: Text(label)),
                    TextButton(onPressed: onPressed, child: Text(button)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<(String, String, VoidCallback)> _missing(
    BuildContext context,
    AppController controller,
  ) => [
    if (controller.contacts.isEmpty)
      ('Who should get your SOS?', 'Choose', () => openAddContacts(context)),
    if (!controller.canText)
      ('Let Amaan send texts', 'Allow', controller.askForTexts),
    if (!controller.canLocate)
      ('Share where you are in an SOS', 'Allow', controller.askForLocation),
    if (controller.pin == null)
      (
        'Set a PIN, so only you can end an SOS',
        'Set',
        () => _open(context, const PinScreen()),
      ),
  ];
}

class _EmergencyCards extends StatelessWidget {
  const _EmergencyCards();

  @override
  Widget build(BuildContext context) {
    final country = AppScope.of(context).country;
    final cards = [
      (
        'assets/alert.png',
        'Police',
        'In danger, or you saw a crime',
        country?.police,
      ),
      (
        'assets/ambulance.png',
        'Ambulance',
        'Someone is hurt or ill',
        country?.ambulance,
      ),
      (
        'assets/flame.png',
        'Fire brigade',
        'Fire, smoke or a gas smell',
        country?.fire,
      ),
    ];
    final helpline = country?.helpline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CountryLine(),
        SizedBox(
          height: 116 + MediaQuery.textScalerOf(context).scale(70),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 6, 6, 14),
            children: [
              for (final (image, title, hint, number) in cards)
                _EmergencyCard(
                  image: image,
                  title: title,
                  hint: hint,
                  number: number ?? internationalNumber,
                ),
              if (helpline != null)
                _EmergencyCard(
                  image: 'assets/contact.png',
                  title: helpline.name,
                  hint: helpline.hint,
                  number: helpline.number,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Says whose numbers these are, and is honest when that is not certain.
class _CountryLine extends StatelessWidget {
  const _CountryLine();

  @override
  Widget build(BuildContext context) {
    final country = AppScope.of(context).country;
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: () => openCountryPicker(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  country == null
                      ? 'We do not know the local numbers here. 112 works on most '
                            'mobile networks, but please check it.'
                      : '${country.flag}  ${country.name}',
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Change',
                style: TextStyle(
                  color: AmaanColors.alarm,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({
    required this.image,
    required this.title,
    required this.hint,
    required this.number,
  });

  final String image;
  final String title;
  final String hint;
  final String number;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Semantics(
        button: true,
        child: Material(
          elevation: 4,
          shadowColor: const Color(0x55FD8080),
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              if (await openDialler(number) || !context.mounted) return;
              showMessage(
                context,
                'This device cannot make calls. Use a phone to call $number.',
              );
            },
            child: Ink(
              width: 264,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(gradient: AmaanColors.sunset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 23,
                        backgroundColor: Colors.white60,
                        child: Image.asset(image, height: 30),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          number,
                          style: const TextStyle(
                            color: AmaanColors.alarm,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SafePlaces extends StatelessWidget {
  const _SafePlaces();

  static const _places = [
    ('assets/police-badge.png', 'Police', 'police station'),
    ('assets/hospital.png', 'Hospital', 'hospital'),
    ('assets/pharmacy.png', 'Pharmacy', 'pharmacy'),
    ('assets/bus-stop.png', 'Bus stop', 'bus station'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (image, label, search) in _places)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  if (await openNearby(search) || !context.mounted) return;
                  showMessage(context, 'Your map app did not open.');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(image, height: 34),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: const TextStyle(fontSize: 13),
                        textAlign: TextAlign.center,
                        // Four in a row: any larger and the words break up.
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 1.3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard();

  @override
  Widget build(BuildContext context) {
    final journey = AppScope.of(context).journey;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openJourneySheet(context),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Get Home Safe',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        journey == null
                            ? 'Send someone your location while you travel'
                            : '${journey.contact.name} gets your next location '
                                  'at ${clock(journey.nextUpdate)}',
                      ),
                      if (journey != null) ...[
                        const SizedBox(height: 6),
                        const Text(
                          'Tap when you are home',
                          style: TextStyle(
                            color: AmaanColors.alarm,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Image.asset(
                'assets/route.jpg',
                height: 140,
                excludeFromSemantics: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FakeCallCard extends StatelessWidget {
  const _FakeCallCard();

  static const _delays = [
    ('Now', Duration.zero),
    ('10 s', Duration(seconds: 10)),
    ('30 s', Duration(seconds: 30)),
    ('1 min', Duration(minutes: 1)),
  ];

  void _ring(BuildContext context, Duration delay) {
    final navigator = Navigator.of(context);
    final caller = AppScope.read(context).callerName;
    if (delay > Duration.zero) {
      showMessage(
        context,
        '$caller will call in ${delay.inSeconds} seconds. Keep Amaan open.',
      );
    }
    Future.delayed(delay, () {
      if (!navigator.mounted) return;
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => FakeCallScreen(caller: caller)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final caller = AppScope.of(context).callerName;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Fake call',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              Text('$caller rings you, so you have a reason to leave'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final (label, delay) in _delays)
                    ActionChip(
                      label: Text(label),
                      onPressed: () => _ring(context, delay),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
