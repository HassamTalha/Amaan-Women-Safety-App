import 'package:material_ui/material_ui.dart';

import '../core/links.dart';
import 'settings_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Amaan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _AboutCard(
            image: 'assets/logo.png',
            title: 'You deserve to be safe!',
            text:
                'Amaan means safety. It tells the people you trust that you need '
                'help, and where you are. It has no account, no server and no '
                'adverts. Your contacts, PIN and recordings never leave this '
                'phone unless you send them.',
          ),
          const _AboutCard(
            image: 'assets/gdsc.png',
            title: 'Where it began',
            text:
                'Built in 2021 for Hackfair 2.0 by the Google Developer Student '
                'Club at COMSATS University Islamabad.',
          ),
          const _AboutCard(
            image: 'assets/cui.png',
            title: 'The Amaan team',
            text:
                'Kanwal Tanveer, Fatima, Mahnoor, Wadood Jamal, Shahzaneer, '
                'Zuwanish, Aftab, M. Hamza and Hassam Talha.\n'
                'Made with love for Her.',
          ),
          const _AboutCard(
            title: 'What it cannot do',
            text:
                'Amaan needs a charged phone and a mobile signal. It is not a '
                'replacement for the police. If you can call them, call them.',
          ),
          TextButton(
            onPressed: () => openPage(projectLink),
            child: const Text('Source code'),
          ),
          TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'Amaan',
              applicationIcon: Image.asset('assets/logo.png', height: 48),
            ),
            child: const Text('Licences'),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.title, required this.text, this.image});

  final String? image;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image != null) ...[
              Image.asset(image!, height: 56, excludeFromSemantics: true),
              const SizedBox(height: 12),
            ],
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(text),
          ],
        ),
      ),
    ),
  );
}
