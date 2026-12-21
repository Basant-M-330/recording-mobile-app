import 'package:audio_session/audio_session.dart';
import 'package:record/record.dart';

class RecordingPermissionDenied implements Exception {}

class RecordingFailure implements Exception {
  const RecordingFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thin wrapper around the platform recorder (`record` package) plus audio
/// session configuration. Nothing here fakes success: every method either
/// completes because the platform recorder actually did the thing, or
/// throws.
class AudioRecorderService {
  AudioRecorderService({AudioRecorder? recorder}) : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  bool _sessionConfigured = false;

  Future<void> _ensureSessionConfigured() async {
    if (_sessionConfigured) return;
    final session = await AudioSession.instance;
    await session.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.allowBluetooth,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech,
          usage: AndroidAudioUsage.voiceCommunication,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ),
    );
    _sessionConfigured = true;
  }

  /// Audio session interruptions (incoming call, another app taking audio
  /// focus) and route changes. The recording controller subscribes to this
  /// to auto-pause/resume rather than silently losing audio.
  Future<Stream<AudioInterruptionEvent>> interruptionEvents() async {
    final session = await AudioSession.instance;
    return session.interruptionEventStream;
  }

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start({required String filePath}) async {
    if (!await hasPermission()) {
      throw RecordingPermissionDenied();
    }
    await _ensureSessionConfigured();
    try {
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
        path: filePath,
      );
    } catch (e) {
      throw RecordingFailure('Could not start recording: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _recorder.pause();
    } catch (e) {
      throw RecordingFailure('Could not pause recording: $e');
    }
  }

  Future<void> resume() async {
    try {
      await _recorder.resume();
    } catch (e) {
      throw RecordingFailure('Could not resume recording: $e');
    }
  }

  /// Returns the final file path, or null if nothing was recorded.
  Future<String?> stop() async {
    try {
      return await _recorder.stop();
    } catch (e) {
      throw RecordingFailure('Could not stop recording: $e');
    }
  }

  Future<void> cancel() => _recorder.cancel();

  Future<bool> isRecording() => _recorder.isRecording();

  /// Amplitude in dBFS, roughly -45 (silence) to 0 (max). UI maps this to a
  /// 0..1 range for the waveform rather than showing raw dBFS.
  Stream<double> amplitudeStream() {
    return _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 150))
        .map((amplitude) => amplitude.current);
  }

  Future<void> dispose() => _recorder.dispose();
}
