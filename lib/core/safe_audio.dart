import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// One saved recording.
class Recording {
  Recording(this.file)
    : at = DateTime.fromMillisecondsSinceEpoch(
        int.parse(file.uri.pathSegments.last.split('.').first),
      );

  final File file;
  final DateTime at;
}

/// Records sound while an SOS is running. Files stay inside the app's private
/// folder until the person shares or deletes them.
class SafeAudio {
  AudioRecorder? _recorder;

  /// A forgotten SOS must not fill the phone.
  static const _longest = Duration(minutes: 30);

  bool get isRecording => _recorder != null;

  Future<void> start() async {
    if (isRecording) return;
    final recorder = _recorder = AudioRecorder();
    final folder = await _folder();
    final name = DateTime.now().millisecondsSinceEpoch;
    await recorder.start(
      const RecordConfig(numChannels: 1, bitRate: 64000),
      path: '${folder.path}/$name.m4a',
    );
    Future<void>.delayed(_longest, () {
      if (identical(_recorder, recorder)) stop();
    });
  }

  Future<void> stop() async {
    final recorder = _recorder;
    _recorder = null;
    await recorder?.stop();
    await recorder?.dispose();
  }

  static Future<bool> askPermission() async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission();
    } finally {
      await recorder.dispose();
    }
  }

  static Future<List<Recording>> saved() async {
    final folder = await _folder();
    final files = folder.listSync().whereType<File>();
    return [
      for (final file in files)
        if (file.path.endsWith('.m4a')) Recording(file),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  static Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}/recordings').create(recursive: true);
  }
}
