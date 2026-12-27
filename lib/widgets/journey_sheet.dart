import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/models.dart';
import '../core/safety_service.dart';
import '../core/sos_message.dart';
import '../screens/add_contacts_screen.dart';
import '../theme.dart';

Future<void> openJourneySheet(BuildContext context) async {
  final controller = AppScope.read(context);
  if (controller.contacts.isEmpty) {
    showMessage(context, 'Add the person who should follow your trip first.');
    return openAddContacts(context);
  }
  final journey = controller.journey;
  if (journey != null) return _endJourney(context, journey);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _JourneySheet(),
  );
}

/// Asks first: a wrong "I got home safe" would stop somebody from worrying at
/// the worst moment.
Future<void> _endJourney(BuildContext context, Journey journey) async {
  final home = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Are you home?'),
      content: Text(
        '${journey.contact.name} gets a text that you are safe, and no more '
        'locations.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not yet'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('I am home'),
        ),
      ],
    ),
  );
  if (home != true || !context.mounted) return;
  final report = await AppScope.read(context).endJourney();
  if (!context.mounted || report == null) return;
  showMessage(
    context,
    report.reachedSomeone
        ? '${journey.contact.name} knows you are home.'
        : 'Trip ended, but the "I got home safe" text was not sent.',
  );
}

class _JourneySheet extends StatefulWidget {
  const _JourneySheet();

  @override
  State<_JourneySheet> createState() => _JourneySheetState();
}

class _JourneySheetState extends State<_JourneySheet> {
  SosContact? _contact;
  int _minutes = 15;

  Future<void> _start(SosContact contact) async {
    final controller = AppScope.read(context);
    final navigator = Navigator.of(context);
    if (!SafetyService.isSupported) {
      await controller.sos.send(SosKind.onMyWay, [contact]);
      navigator.pop();
      return;
    }
    final started = await controller.startJourney(
      contact,
      Duration(minutes: _minutes),
    );
    if (!mounted) return;
    if (started) {
      showMessage(context, '${contact.name} is getting your location.');
    } else {
      showMessage(context, 'Get Home Safe needs texts and location.');
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final contacts = AppScope.of(context).contacts;
    final chosen = _contact ?? contacts.first;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Get Home Safe',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Text(
              SafetyService.isSupported
                  ? 'One person gets a text with your location until you say you '
                        'are home. Each text costs the same as any other.'
                  : 'iPhones do not let apps send texts by themselves, so this '
                        'opens one message with your location for you to send.',
            ),
            const SizedBox(height: 8),
            RadioGroup<SosContact>(
              groupValue: chosen,
              onChanged: (contact) => setState(() => _contact = contact),
              child: Column(
                children: [
                  for (final contact in contacts)
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      value: contact,
                      title: Text(contact.name),
                      subtitle: Text(contact.phone),
                    ),
                ],
              ),
            ),
            if (SafetyService.isSupported) ...[
              const SizedBox(height: 8),
              const Text('How often?'),
              const SizedBox(height: 6),
              SegmentedButton(
                showSelectedIcon: false,
                segments: [
                  for (final minutes in const [5, 15, 30])
                    ButtonSegment(value: minutes, label: Text('$minutes min')),
                ],
                selected: {_minutes},
                onSelectionChanged: (value) =>
                    setState(() => _minutes = value.single),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => _start(chosen),
              child: Text(
                SafetyService.isSupported ? 'Start' : 'Open Messages',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
