import 'package:material_ui/material_ui.dart';

import '../core/tips.dart';

class TipsCarousel extends StatelessWidget {
  const TipsCarousel({super.key, required this.onOpen});

  final ValueChanged<Tip> onOpen;

  @override
  Widget build(BuildContext context) {
    // The full text is on the tips screen, at any size. Here it has to fit.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    return SizedBox(
      height: 48 + scaler.scale(104),
      child: PageView(
        controller: PageController(viewportFraction: 0.9),
        children: [
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.4,
                child: TipCard(tip: tip, onTap: () => onOpen(tip), lines: 2),
              ),
            ),
        ],
      ),
    );
  }
}

class TipCard extends StatelessWidget {
  const TipCard({
    super.key,
    required this.tip,
    required this.onTap,
    this.lines,
  });

  final Tip tip;
  final VoidCallback onTap;
  final int? lines;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFF1ECFF),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tip.title,
                      maxLines: lines == null ? null : 1,
                      overflow: lines == null ? null : TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tip.summary,
                      maxLines: lines,
                      overflow: lines == null ? null : TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Read on ${tip.source}',
                      style: const TextStyle(
                        color: Color(0xFF5B2FD6),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Image.asset(
                  tip.image,
                  height: 38,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
