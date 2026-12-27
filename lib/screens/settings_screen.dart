import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app.dart';
import '../core/emergency_numbers.dart';
import '../core/models.dart';
import '../core/safety_service.dart';
import '../theme.dart';
import 'about_screen.dart';
import 'pin_screen.dart';
import 'recordings_screen.dart';

const projectLink = 'https://github.com/HassamTalha/Amaan-Women-Safety-App';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final country = controller.country;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const _Section('Protection'),
          if (SafetyService.isSupported)
            _Toggle(
              image: 'assets/shake.png',
              title: 'Safe Shake',
              hint: 'Shake the phone hard to send an SOS, even with the screen off',
              value: controller.safeShake,
              onChanged: (on) async {
                if (!await controller.setSafeShake(on) && context.mounted) {
                  showMessage(context, 'Safe Shake needs texts and location.');
                }
              },
            ),
          if (controller.safeShake) const _StrengthPicker(),
          _Toggle(
            icon: Icons.mic,
            title: 'Safe Audio',
            hint: 'Record sound during an SOS. It stays on this phone',
            value: controller.safeAudio,
            onChanged: (on) async {
              if (!await controller.setSafeAudio(on) && context.mounted) {
                showMessage(context, 'Safe Audio needs the microphone.');
              }
            },
          ),
          _Item(
            icon: Icons.graphic_eq,
            title: 'Recordings',
            hint: 'Listen, share or delete',
            onTap: () => _open(context, const RecordingsScreen()),
          ),
          _Item(
            image: 'assets/pin.png',
            title: controller.pin == null ? 'Set a PIN' : 'Change PIN',
            hint: 'Needed to end an SOS, so only you can',
            onTap: () => _open(context, const PinScreen()),
          ),
          const _Section('Personal'),
          _Item(
            image: 'assets/police-badge.png',
            title: 'Emergency numbers',
            hint: [
              country == null
                  ? 'Unknown country'
                  : '${country.flag}  ${country.name}',
              if (controller.chosenCountry == null) 'found by your phone',
            ].join(', '),
            onTap: () => openCountryPicker(context),
          ),
          _Item(
            image: 'assets/phone_red.png',
            title: 'Fake caller',
            hint: controller.callerName,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => const _CallerDialog(),
            ),
          ),
          const _Section('Application'),
          _Item(
            image: 'assets/info.png',
            title: 'About Amaan',
            onTap: () => _open(context, const AboutScreen()),
          ),
          _Item(
            image: 'assets/share.png',
            title: 'Share Amaan',
            onTap: () => SharePlus.instance.share(
              ShareParams(
                text: 'Amaan sends an SOS with your location: $projectLink',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
  );
}

class _Picture extends StatelessWidget {
  const _Picture({this.image, this.icon});

  final String? image;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: AmaanColors.blush,
    child: image == null
        ? Icon(icon, color: AmaanColors.alarm)
        : Image.asset(image!, height: 24, excludeFromSemantics: true),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    this.image,
    this.icon,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String? image;
  final IconData? icon;
  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: _Picture(image: image, icon: icon),
    title: Text(title),
    subtitle: Text(hint),
    value: value,
    onChanged: onChanged,
  );
}

class _Item extends StatelessWidget {
  const _Item({
    this.image,
    this.icon,
    required this.title,
    required this.onTap,
    this.hint,
  });

  final String? image;
  final IconData? icon;
  final String title;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: _Picture(image: image, icon: icon),
    title: Text(title),
    subtitle: hint == null ? null : Text(hint!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class _StrengthPicker extends StatelessWidget {
  const _StrengthPicker();

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(72, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How hard do you need to shake?'),
          const SizedBox(height: 6),
          SegmentedButton(
            showSelectedIcon: false,
            segments: [
              for (final strength in ShakeStrength.values)
                ButtonSegment(value: strength, label: Text(strength.label)),
            ],
            selected: {controller.shakeStrength},
            onSelectionChanged: (value) =>
                controller.setShakeStrength(value.single),
          ),
        ],
      ),
    );
  }
}

class _CallerDialog extends StatefulWidget {
  const _CallerDialog();

  @override
  State<_CallerDialog> createState() => _CallerDialogState();
}

class _CallerDialogState extends State<_CallerDialog> {
  late final _name = TextEditingController(
    text: AppScope.read(context).callerName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Who should call you?'),
    content: TextField(
      controller: _name,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(labelText: 'Name on the screen'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final name = _name.text.trim();
          if (name.isNotEmpty) AppScope.read(context).setCallerName(name);
          Navigator.of(context).pop();
        },
        child: const Text('Save'),
      ),
    ],
  );
}

Future<void> openCountryPicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CountrySheet(),
    );

class _CountrySheet extends StatefulWidget {
  const _CountrySheet();

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _search = '';

  Future<void> _choose(String? code) async {
    final navigator = Navigator.of(context);
    await AppScope.read(context).chooseCountry(code);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final here = findCountry(controller.detectedCountry);
    final shown = [
      for (final country in countries)
        if (country.name.toLowerCase().contains(_search)) country,
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (value) =>
                setState(() => _search = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              labelText: 'Search a country',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              if (_search.isEmpty)
                ListTile(
                  leading: const Icon(Icons.my_location),
                  title: const Text('Follow my phone'),
                  subtitle: Text(
                    here == null
                        ? 'Changes when you travel'
                        : 'Now ${here.name}. Changes when you travel',
                  ),
                  trailing: controller.chosenCountry == null
                      ? const Icon(Icons.check, color: AmaanColors.alarm)
                      : null,
                  onTap: () => _choose(null),
                ),
              for (final country in shown)
                ListTile(
                  leading: Text(
                    country.flag,
                    style: const TextStyle(fontSize: 26),
                  ),
                  title: Text(country.name),
                  subtitle: Text(_numbers(country)),
                  trailing: controller.chosenCountry == country.code
                      ? const Icon(Icons.check, color: AmaanColors.alarm)
                      : null,
                  onTap: () => _choose(country.code),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _numbers(Country country) =>
      {country.police, country.ambulance, country.fire}.length == 1
      ? 'All emergencies ${country.police}'
      : 'Police ${country.police}, ambulance ${country.ambulance}, fire ${country.fire}';
}
