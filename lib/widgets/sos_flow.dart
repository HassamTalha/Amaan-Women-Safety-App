import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../core/emergency_numbers.dart';
import '../core/links.dart';
import '../core/sos_service.dart';
import '../screens/add_contacts_screen.dart';
import '../theme.dart';
import 'pin_field.dart';

/// Counts down, sends the SOS, then shows who it reached.
Future<void> sosFlow(BuildContext context) async {
  final controller = AppScope.read(context);
  if (controller.contacts.isEmpty) {
    showMessage(context, 'Choose who should get your SOS first.');
    await openAddContacts(context);
    return;
  }
  if (!controller.canText && !await controller.askForTexts()) {
    if (context.mounted) {
      showMessage(context, 'Amaan needs permission to send texts.');
    }
    return;
  }
  if (!context.mounted) return;

  final report = await Navigator.of(context).push(
    PageRouteBuilder<SosReport>(
      pageBuilder: (_, _, _) => const _CountdownScreen(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
  if (report == null || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReportSheet(report: report),
  );
}

/// Tells everyone the alert is over. Asks for the PIN if there is one, so that
/// somebody who took the phone cannot call off the help.
Future<void> endSosFlow(BuildContext context) async {
  final controller = AppScope.read(context);
  final pin = controller.pin;
  if (pin != null) {
    final correct = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PinSheet(pin: pin),
    );
    if (correct != true || !context.mounted) return;
  }
  final report = await controller.endSos();
  if (!context.mounted) return;
  showMessage(
    context,
    report.failed.isEmpty
        ? 'We are glad you are safe. Your contacts have been told.'
        : 'SOS ended, but some contacts did not get the "I am safe" text.',
  );
}

class _CountdownScreen extends StatefulWidget {
  const _CountdownScreen();

  @override
  State<_CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<_CountdownScreen> {
  int _left = 5;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left == 1) {
        _send();
      } else {
        HapticFeedback.heavyImpact();
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _send() async {
    _timer.cancel();
    setState(() => _left = 0);
    final navigator = Navigator.of(context);
    navigator.pop(await AppScope.read(context).sendSos());
  }

  @override
  Widget build(BuildContext context) {
    final sending = _left == 0;
    return PopScope(
      canPop: !sending,
      child: Scaffold(
        backgroundColor: AmaanColors.alarm,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Text(
                    sending ? 'Sending your SOS' : 'Sending your SOS in',
                    style: const TextStyle(fontSize: 22),
                  ),
                  SizedBox(
                    height: 190,
                    child: Center(
                      child: sending
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              '$_left',
                              style: const TextStyle(
                                fontSize: 120,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                            ),
                    ),
                  ),
                  Text(
                    sending
                        ? 'Finding where you are.'
                        : 'Your contacts get a text with your location.',
                  ),
                  const Spacer(),
                  if (!sending) ...[
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AmaanColors.alarm,
                        minimumSize: const Size.fromHeight(60),
                      ),
                      onPressed: _send,
                      child: const Text('Send now'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                        minimumSize: const Size.fromHeight(60),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportSheet extends StatelessWidget {
  const _ReportSheet({required this.report});

  final SosReport report;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final police = controller.country?.police ?? internationalNumber;
    final title = switch (report) {
      SosReport(reachedSomeone: false) => 'Your SOS was not sent',
      _ when !controller.textsAreAutomatic => 'Press Send in Messages',
      _ => 'Your SOS is on its way',
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              report.hasLocation
                  ? 'The text includes a map link to where you are.'
                  : 'Your phone could not find where you are, so the text asks them to call you.',
            ),
            const SizedBox(height: 12),
            for (final contact in report.contacts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  report.failed.containsKey(contact)
                      ? Icons.error_outline
                      : Icons.check_circle_outline,
                  color: report.failed.containsKey(contact)
                      ? AmaanColors.alarm
                      : const Color(0xFF1F7A4D),
                ),
                title: Text(contact.name),
                subtitle: Text(report.failed[contact] ?? contact.phone),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openDialler(police),
              icon: const Icon(Icons.call),
              label: Text('Call the police on $police'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinSheet extends StatefulWidget {
  const _PinSheet({required this.pin});

  final String pin;

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Enter your PIN to end the SOS',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          PinField(
            error: _error,
            onDone: (entered) {
              if (entered == widget.pin) {
                Navigator.of(context).pop(true);
              } else {
                setState(() => _error = 'That PIN is not right. Try again.');
              }
            },
          ),
        ],
      ),
    );
  }
}
