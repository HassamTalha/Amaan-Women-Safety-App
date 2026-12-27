import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';

import '../core/links.dart';
import '../core/tips.dart';
import '../widgets/tips_carousel.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Safety tips')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Lottie.asset(
            'assets/reading.json',
            height: 180,
            repeat: false,
            animate: !still,
          ),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: TipCard(tip: tip, onTap: () => openPage(tip.link)),
            ),
        ],
      ),
    );
  }
}
