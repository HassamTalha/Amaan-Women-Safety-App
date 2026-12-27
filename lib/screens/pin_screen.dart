import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/pin_field.dart';

enum _Step { current, choose, repeat }

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  late final _old = AppScope.read(context).pin;
  late _Step _step = _old == null ? _Step.choose : _Step.current;
  String _new = '';
  String? _error;

  Future<void> _entered(String pin) async {
    switch (_step) {
      case _Step.current:
        final right = pin == _old;
        setState(() {
          _error = right ? null : 'That is not your current PIN.';
          if (right) _step = _Step.choose;
        });
      case _Step.choose:
        setState(() {
          _error = null;
          _new = pin;
          _step = _Step.repeat;
        });
      case _Step.repeat when pin != _new:
        setState(() {
          _error = 'The two PINs were not the same. Start again.';
          _step = _Step.choose;
        });
      case _Step.repeat:
        final navigator = Navigator.of(context);
        await AppScope.read(context).setPin(pin);
        if (!mounted) return;
        showMessage(context, 'Your PIN is saved.');
        navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? 'Set a PIN' : 'Change PIN')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Image.asset('assets/pin.png', height: 64),
              const SizedBox(height: 16),
              Text(
                switch (_step) {
                  _Step.current => 'Enter your current PIN',
                  _Step.choose => 'Choose four digits',
                  _Step.repeat => 'Enter them once more',
                },
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              PinField(error: _error, onDone: _entered),
              const SizedBox(height: 20),
              const Text(
                'You need it to end an SOS. Amaan cannot recover it, so pick '
                'one you will still know when you are frightened.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
