import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/safe_audio.dart';
import '../core/safety_service.dart';
import '../theme.dart';

class RecordingsScreen extends StatefulWidget {
  const RecordingsScreen({super.key});

  @override
  State<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends State<RecordingsScreen> {
  final _player = AudioPlayer();
  List<Recording>? _recordings;
  String? _playing;

  @override
  void initState() {
    super.initState();
    _load();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = null);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final recordings = await SafeAudio.saved();
    if (mounted) setState(() => _recordings = recordings);
  }

  Future<void> _toggle(Recording recording) async {
    final path = recording.file.path;
    if (_playing == path) {
      await _player.stop();
      setState(() => _playing = null);
      return;
    }
    setState(() => _playing = path);
    try {
      await _player.play(DeviceFileSource(path));
    } on Exception {
      if (!mounted) return;
      setState(() => _playing = null);
      showMessage(context, 'This recording cannot be played.');
    }
  }

  Future<void> _delete(Recording recording) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this recording?'),
        content: const Text(
          'It is only on this phone, so it cannot come back.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    if (_playing == recording.file.path) await _toggle(recording);
    await recording.file.delete();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final recordings = _recordings;
    return Scaffold(
      appBar: AppBar(title: const Text('Recordings')),
      body: recordings == null
          ? const Center(child: CircularProgressIndicator())
          : recordings.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Nothing recorded yet. Turn on Safe Audio in Settings, and '
                'Amaan records sound during an SOS.',
              ),
            )
          : ListView(
              children: [
                for (final recording in recordings)
                  ListTile(
                    leading: IconButton.filledTonal(
                      tooltip: _playing == recording.file.path
                          ? 'Stop'
                          : 'Play',
                      onPressed: () => _toggle(recording),
                      icon: Icon(
                        _playing == recording.file.path
                            ? Icons.stop
                            : Icons.play_arrow,
                      ),
                    ),
                    title: Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(recording.at),
                    ),
                    subtitle: Text(clock(recording.at)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Share',
                          icon: const Icon(Icons.share_outlined),
                          onPressed: () => SharePlus.instance.share(
                            ShareParams(files: [XFile(recording.file.path)]),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(recording),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
