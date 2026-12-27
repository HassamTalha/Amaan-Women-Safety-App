import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vibration/vibration.dart';

/// Looks and sounds like someone is calling.
class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key, required this.caller});

  final String caller;

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  final _player = AudioPlayer();
  Timer? _timer;
  int? _seconds;

  bool get _answered => _seconds != null;

  @override
  void initState() {
    super.initState();
    _player
      ..setReleaseMode(ReleaseMode.loop)
      ..play(AssetSource('ring.wav'));
    Vibration.vibrate(pattern: [0, 900, 1100], repeat: 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    Vibration.cancel();
    super.dispose();
  }

  void _answer() {
    _player.stop();
    Vibration.cancel();
    setState(() => _seconds = 0);
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _seconds = _seconds! + 1),
    );
  }

  void _hangUp() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final seconds = _seconds ?? 0;
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF53377A), Color(0xFF1F2733)],
          ),
        ),
        child: SafeArea(
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  Text(_answered ? time : 'Incoming call'),
                  const SizedBox(height: 8),
                  Text(
                    widget.caller,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text('Mobile'),
                  const Spacer(),
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: Colors.white24,
                    child: Text(
                      widget.caller.characters.first.toUpperCase(),
                      style: const TextStyle(fontSize: 48, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallButton(
                        label: _answered ? 'End' : 'Decline',
                        icon: Icons.call_end,
                        color: const Color(0xFFD93025),
                        onPressed: _hangUp,
                      ),
                      if (!_answered)
                        _CallButton(
                          label: 'Answer',
                          icon: Icons.call,
                          color: const Color(0xFF1E8E3E),
                          onPressed: _answer,
                        ),
                    ],
                  ),
                  const SizedBox(height: 56),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      IconButton.filled(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          fixedSize: const Size.square(72),
        ),
        icon: Icon(icon, size: 32),
      ),
      const SizedBox(height: 8),
      ExcludeSemantics(child: Text(label)),
    ],
  );
}
