import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../application/recording_providers.dart';
import '../widgets/live_transcript_panel.dart';
import '../widgets/waveform_bars.dart';

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key});

  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  @override
  void initState() {
    super.initState();
    // No title prompt (see docs/implementation_plan.md): opening this
    // screen starts recording immediately. The AI pipeline names the
    // meeting later, once it has something to name it from.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recordingControllerProvider.notifier).start('');
    });
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '${h.toString().padLeft(2, '0')}:$mm:$ss' : '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordingControllerProvider);
    final controller = ref.read(recordingControllerProvider.notifier);

    ref.listen(recordingControllerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!), backgroundColor: AppColors.danger),
        );
      }
    });

    final isIdle = state.phase == RecordingPhase.idle;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (!isIdle) {
              _confirmLeave(context, controller);
            } else {
              context.pop();
            }
          },
        ),
        title: const Text('Record meeting'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isIdle) ...[
                const Spacer(),
                if (state.errorMessage != null) ...[
                  const Icon(Icons.mic_off_rounded, color: AppColors.danger, size: 48),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(label: 'Try again', onPressed: () => controller.start('')),
                ] else
                  const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                const Spacer(),
              ] else ...[
                const SizedBox(height: AppSpacing.xl),
                _RecordingIndicator(state: state),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  state.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _formatDuration(state.elapsed),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                WaveformBars(amplitude: state.phase == RecordingPhase.recording ? state.amplitude : 0),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: LiveTranscriptPanel(
                    segments: state.liveSegments,
                    speakers: state.liveSpeakers,
                    showSpeakerLabels: state.showSpeakerLabels,
                    onToggleSpeakerLabels: controller.toggleSpeakerLabels,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.phase == RecordingPhase.stopping
                            ? null
                            : () => _confirmDiscard(context, controller),
                        child: const Text('Discard'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: state.phase == RecordingPhase.stopping
                            ? null
                            : () {
                                if (state.phase == RecordingPhase.recording) {
                                  controller.pause();
                                } else {
                                  controller.resume();
                                }
                              },
                        child: Text(state.phase == RecordingPhase.recording ? 'Pause' : 'Resume'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Stop & save',
                  isLoading: state.phase == RecordingPhase.stopping,
                  onPressed: () async {
                    await controller.stop();
                    if (context.mounted) context.pop();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context, RecordingController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard recording?'),
        content: const Text('The audio recorded so far will be deleted. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.discard();
      if (context.mounted) context.pop();
    }
  }

  Future<void> _confirmLeave(BuildContext context, RecordingController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave without stopping?'),
        content: const Text('Recording will keep running in the background until you stop it.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Stay')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) context.pop();
  }
}

class _RecordingIndicator extends StatefulWidget {
  const _RecordingIndicator({required this.state});
  final RecordingSessionState state;

  @override
  State<_RecordingIndicator> createState() => _RecordingIndicatorState();
}

class _RecordingIndicatorState extends State<_RecordingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blinkController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRecording = widget.state.phase == RecordingPhase.recording;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeTransition(
          opacity: isRecording ? _blinkController : const AlwaysStoppedAnimation(1),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isRecording ? AppColors.danger : AppColors.warning,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          isRecording ? 'Recording' : 'Paused',
          style: const TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
