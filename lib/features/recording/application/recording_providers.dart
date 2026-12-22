import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../data/audio_recorder_service.dart';
import '../data/recording_repository.dart';

final audioRecorderServiceProvider = Provider<AudioRecorderService>((ref) {
  final service = AudioRecorderService();
  ref.onDispose(service.dispose);
  return service;
});

final recordingRepositoryProvider = Provider<RecordingRepository>((ref) {
  return RecordingRepository(
    database: ref.watch(appDatabaseProvider),
    recorder: ref.watch(audioRecorderServiceProvider),
    uploadApi: ref.watch(meetingsUploadApiProvider),
  );
});

enum RecordingPhase { idle, recording, paused, stopping }

class RecordingSessionState {
  const RecordingSessionState({
    this.phase = RecordingPhase.idle,
    this.meetingId,
    this.title = '',
    this.elapsed = Duration.zero,
    this.amplitude = 0,
    this.errorMessage,
    this.pausedByInterruption = false,
  });

  final RecordingPhase phase;
  final String? meetingId;
  final String title;
  final Duration elapsed;
  final double amplitude; // normalized 0..1
  final String? errorMessage;
  final bool pausedByInterruption;

  RecordingSessionState copyWith({
    RecordingPhase? phase,
    String? meetingId,
    String? title,
    Duration? elapsed,
    double? amplitude,
    String? errorMessage,
    bool? pausedByInterruption,
  }) {
    return RecordingSessionState(
      phase: phase ?? this.phase,
      meetingId: meetingId ?? this.meetingId,
      title: title ?? this.title,
      elapsed: elapsed ?? this.elapsed,
      amplitude: amplitude ?? this.amplitude,
      errorMessage: errorMessage,
      pausedByInterruption: pausedByInterruption ?? this.pausedByInterruption,
    );
  }
}

/// Normalizes recorder dBFS (~ -45 silence .. 0 max) into 0..1 for the
/// waveform widget.
double _normalizeDbfs(double dbfs) {
  const minDb = -45.0;
  if (dbfs.isNaN || dbfs <= minDb) return 0;
  if (dbfs >= 0) return 1;
  return (dbfs - minDb) / -minDb;
}

class RecordingController extends StateNotifier<RecordingSessionState> {
  RecordingController(this._ref) : super(const RecordingSessionState());

  final Ref _ref;
  Timer? _ticker;
  Timer? _heartbeatTimer;
  StreamSubscription<double>? _amplitudeSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;

  RecordingRepository get _repository => _ref.read(recordingRepositoryProvider);
  AudioRecorderService get _recorder => _ref.read(audioRecorderServiceProvider);

  Future<void> start(String title) async {
    if (state.phase != RecordingPhase.idle) return;
    try {
      final active = await _repository.startRecording(title.trim().isEmpty ? 'Untitled meeting' : title);
      state = RecordingSessionState(
        phase: RecordingPhase.recording,
        meetingId: active.meetingId,
        title: active.title,
      );
      _startTicker();
      _startHeartbeat();
      _subscribeToAmplitude();
      _subscribeToInterruptions();
    } on RecordingPermissionDenied {
      state = state.copyWith(
        errorMessage: 'Microphone permission is required to record meetings.',
      );
    } on RecordingFailure catch (e) {
      state = state.copyWith(errorMessage: e.message);
    }
  }

  Future<void> pause({bool fromInterruption = false}) async {
    if (state.phase != RecordingPhase.recording) return;
    await _recorder.pause();
    _ticker?.cancel();
    state = state.copyWith(phase: RecordingPhase.paused, pausedByInterruption: fromInterruption);
  }

  Future<void> resume() async {
    if (state.phase != RecordingPhase.paused) return;
    await _recorder.resume();
    _startTicker();
    state = state.copyWith(phase: RecordingPhase.recording, pausedByInterruption: false);
  }

  Future<void> stop() async {
    final meetingId = state.meetingId;
    if (meetingId == null) return;
    state = state.copyWith(phase: RecordingPhase.stopping);
    await _repository.stopAndEnqueue(meetingId: meetingId, elapsedMs: state.elapsed.inMilliseconds);
    await _reset();
  }

  Future<void> discard() async {
    final meetingId = state.meetingId;
    if (meetingId == null) return;
    await _repository.discard(meetingId);
    await _reset();
  }

  Future<void> _reset() async {
    _ticker?.cancel();
    _heartbeatTimer?.cancel();
    await _amplitudeSub?.cancel();
    await _interruptionSub?.cancel();
    state = const RecordingSessionState();
  }

  void _startTicker() {
    _ticker?.cancel();
    final start = DateTime.now().subtract(state.elapsed);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(elapsed: DateTime.now().difference(start));
    });
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    final meetingId = state.meetingId;
    if (meetingId == null) return;
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      _repository.heartbeat(meetingId);
    });
  }

  void _subscribeToAmplitude() {
    _amplitudeSub?.cancel();
    _amplitudeSub = _recorder.amplitudeStream().listen((dbfs) {
      state = state.copyWith(amplitude: _normalizeDbfs(dbfs));
    });
  }

  void _subscribeToInterruptions() {
    _interruptionSub?.cancel();
    _recorder.interruptionEvents().then((stream) {
      _interruptionSub = stream.listen((event) {
        if (event.begin) {
          pause(fromInterruption: true);
        } else if (state.pausedByInterruption) {
          resume();
        }
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _heartbeatTimer?.cancel();
    _amplitudeSub?.cancel();
    _interruptionSub?.cancel();
    super.dispose();
  }
}

final recordingControllerProvider =
    StateNotifierProvider<RecordingController, RecordingSessionState>((ref) {
  return RecordingController(ref);
});
