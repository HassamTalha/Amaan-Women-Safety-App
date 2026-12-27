import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';

import '../app.dart';
import '../core/safety_service.dart';
import '../theme.dart';
import 'main_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _start(BuildContext context) async {
    final navigator = Navigator.of(context);
    await AppScope.read(context).finishWelcome();
    await navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AmaanColors.coral,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Image.asset('assets/logo.png', height: 96),
              Expanded(
                child: Lottie.asset('assets/blossoms.json', animate: !still),
              ),
              const Text(
                'AMAAN',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const Text(
                'You deserve to be safe!',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                // Only Android lets an app listen for a shake.
                '${SafetyService.isSupported ? 'One tap or a hard shake' : 'One tap'} '
                'tells the people you trust that you need help, and where you '
                'are. Everything stays on your phone.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AmaanColors.ink,
                  ),
                  onPressed: () => _start(context),
                  child: const Text('Get started'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
