import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../languages/application/languages_providers.dart';
import '../../../languages/domain/language.dart';
import '../../../meetings/application/meetings_providers.dart';
import '../../application/meeting_detail_providers.dart';
import '../../domain/meeting_speaker.dart';
import '../widgets/playback_bar.dart';

/// A 429 from the backend's rate limiter is routine under normal polling
/// load (several endpoints polled every few seconds), not a real failure --
/// shown as a brief, friendly message instead of the raw DioException text
/// the other error branches fall back to.
String _describeLoadError(String what, Object error) {
  if (error is DioException && error.response?.statusCode == 429) {
    return 'Still syncing -- retrying shortly...';
  }
  return 'Could not load $what: $error';
}

/// Shows everything Phase 4's AI pipeline produced for one meeting:
/// playback, summary, speakers (with enrollment), and the transcript.
/// Keyed by the *local* meeting id -- the backend id and audio id are
/// looked up from the local database, since they may not exist yet if
/// the meeting hasn't synced/uploaded.
class MeetingDetailScreen extends ConsumerStatefulWidget {
  const MeetingDetailScreen({super.key, required this.localMeetingId});

  final String localMeetingId;

  @override
  ConsumerState<MeetingDetailScreen> createState() => _MeetingDetailScreenState();
}

class _MeetingDetailScreenState extends ConsumerState<MeetingDetailScreen> {
  // The AI pipeline (diarization, transcription, summarization) keeps
  // running after this screen is already open -- title/summary/speakers
  // are each a one-shot fetch (FutureProvider.autoDispose), so without
  // this they'd keep showing "still processing" forever once the pipeline
  // actually finishes, until the user backs out and reopens the screen.
  // Re-fetching every few seconds while the screen is open is cheap and
  // means results just appear once they're ready.
  Timer? _pollTimer;
  String? _polledBackendId;

  void _ensurePolling(String backendId, String? audioId) {
    if (_polledBackendId == backendId) return;
    _polledBackendId = backendId;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      ref.invalidate(summaryProvider(backendId));
      ref.invalidate(speakersProvider(backendId));
      ref.invalidate(transcriptProvider(backendId));
      if (audioId != null) ref.invalidate(processingStatusProvider(audioId));
      ref.invalidate(
        meetingTitleSyncProvider((localMeetingId: widget.localMeetingId, backendId: backendId)),
      );
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localMeetingAsync = ref.watch(localMeetingProvider(widget.localMeetingId));
    final localRecordingAsync = ref.watch(localRecordingForMeetingProvider(widget.localMeetingId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(localMeetingAsync.valueOrNull?.title ?? 'Meeting')),
      body: localMeetingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, _) => Center(
          child: Text('Could not load meeting: $error', style: const TextStyle(color: AppColors.danger)),
        ),
        data: (meeting) {
          if (meeting == null) {
            return const Center(
              child: Text('Meeting not found', style: TextStyle(color: AppColors.secondaryText)),
            );
          }
          final backendId = meeting.backendId;
          if (backendId == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'This meeting hasn\'t finished syncing yet. Transcript, speakers and '
                  'summary will appear here once it uploads.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            );
          }

          // A streamed (chunked-capture) recording never gets a plain
          // audioId -- only streamingAudioId is set, by setStreaming. Both
          // name the same kind of backend upload id as far as playback is
          // concerned, so either one is fine to play back.
          final localRecording = localRecordingAsync.valueOrNull;
          final audioId = localRecording?.audioId ?? localRecording?.streamingAudioId;

          _ensurePolling(backendId, audioId);

          // Fire-and-forget: pulls the AI-assigned title down once it
          // exists. Errors are ignored here -- the local placeholder title
          // just stays until the next time this screen opens.
          ref.watch(
            meetingTitleSyncProvider((localMeetingId: widget.localMeetingId, backendId: backendId)),
          );

          // Tells "still processing" apart from "the pipeline finished but
          // there was nothing to transcribe" (quiet audio, no real speech)
          // -- otherwise every empty section below would honestly, but
          // unhelpfully, keep saying "may still be processing" forever.
          final processingStatus =
              audioId != null ? ref.watch(processingStatusProvider(audioId)).valueOrNull : null;
          final pipelineDone = processingStatus == 'completed' || processingStatus == 'failed';
          final transcript = ref.watch(transcriptProvider(backendId)).valueOrNull;
          final noSpeechDetected = pipelineDone && (transcript?.isEmpty ?? false);

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (audioId != null) ...[
                PlaybackBar(audioId: audioId),
                const SizedBox(height: AppSpacing.lg),
              ],
              _SummarySection(meetingId: backendId, noSpeechDetected: noSpeechDetected),
              const SizedBox(height: AppSpacing.lg),
              _SpeakersSection(meetingId: backendId, noSpeechDetected: noSpeechDetected),
              const SizedBox(height: AppSpacing.lg),
              _TranscriptSection(meetingId: backendId, noSpeechDetected: noSpeechDetected),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
      ),
    );
  }
}

class _SummarySection extends ConsumerWidget {
  const _SummarySection({required this.meetingId, required this.noSpeechDetected});
  final String meetingId;
  final bool noSpeechDetected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(summaryProvider(meetingId));
    // Shares the Transcript section's language picker (same meetingId
    // key) rather than a second control of its own -- one choice of
    // "read in" language, honored by both, rather than two pickers that
    // could disagree with each other.
    final readLanguage = ref.watch(transcriptLanguageProvider(meetingId));
    final translationAsync = readLanguage == null
        ? null
        : ref.watch(
            transcriptTranslationProvider((meetingId: meetingId, language: readLanguage)),
          );
    final translation = translationAsync?.valueOrNull;
    final languagesByCode = ref.watch(languagesByCodeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading('Summary'),
        if (readLanguage != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              translationAsync!.isLoading
                  ? 'Translating...'
                  : translationAsync.hasError
                      ? 'Could not translate: ${translationAsync.error}'
                      : 'Translated to ${languagesByCode[readLanguage]?.name ?? readLanguage}',
              style: TextStyle(
                color: translationAsync.hasError ? AppColors.danger : AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ),
        ],
        summaryAsync.when(
          loading: () => const AppCard(
            child: SizedBox(
              height: 40,
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ),
          ),
          error: (error, _) => AppCard(
            child: Text(_describeLoadError('summary', error), style: const TextStyle(color: AppColors.danger)),
          ),
          data: (summary) {
            if (summary == null) {
              return AppCard(
                child: Text(
                  noSpeechDetected
                      ? 'The voice wasn\'t recorded clearly enough to summarize -- try '
                          'recording again closer to the microphone, or in a quieter spot.'
                      : 'No summary yet -- it may still be processing, or '
                          'summarization isn\'t configured for this meeting.',
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
              );
            }
            final overview = translation?.overview ?? summary.overview;
            final decisions = translation?.decisions ?? summary.decisions;
            final actionItems = translation?.actionItems ?? summary.actionItems;
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (translation != null && translation.title.isNotEmpty) ...[
                    Text(
                      translation.title,
                      style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  Text(overview, style: const TextStyle(color: AppColors.text)),
                  if (decisions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Decisions',
                      style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    for (final decision in decisions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $decision', style: const TextStyle(color: AppColors.text)),
                      ),
                  ],
                  if (actionItems.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Action items',
                      style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    for (final item in actionItems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $item', style: const TextStyle(color: AppColors.text)),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SpeakersSection extends ConsumerStatefulWidget {
  const _SpeakersSection({required this.meetingId, required this.noSpeechDetected});
  final String meetingId;
  final bool noSpeechDetected;

  @override
  ConsumerState<_SpeakersSection> createState() => _SpeakersSectionState();
}

class _SpeakersSectionState extends ConsumerState<_SpeakersSection> {
  // Cluster labels already asked about (or in the middle of being asked
  // about) this time the screen is open -- without this, every rebuild
  // triggered by the dialog itself would just reopen it.
  final Set<String> _prompted = {};
  bool _isPrompting = false;

  Future<void> _showEnrollDialog(MeetingSpeaker speaker) async {
    final controller = TextEditingController(text: speaker.voiceProfileName ?? '');
    final name = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Whose voice is this?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('A new voice (${speaker.clusterLabel}) was detected in this meeting.'),
            const SizedBox(height: AppSpacing.sm),
            _SpeakerSampleButton(meetingId: widget.meetingId, clusterLabel: speaker.clusterLabel),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Person\'s name'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Skip')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;

    try {
      await ref.read(speakerEnrollmentControllerProvider).enroll(
            meetingId: widget.meetingId,
            clusterLabel: speaker.clusterLabel,
            name: name,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save: $e')),
        );
      }
    }
  }

  void _promptForUnmatchedSpeakers(List<MeetingSpeaker> speakers) {
    final unmatched =
        speakers.where((s) => s.voiceProfileName == null && !_prompted.contains(s.clusterLabel));
    if (unmatched.isEmpty || _isPrompting) return;

    _isPrompting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final speaker in unmatched) {
        _prompted.add(speaker.clusterLabel);
        if (!mounted) break;
        await _showEnrollDialog(speaker);
      }
      _isPrompting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final speakersAsync = ref.watch(speakersProvider(widget.meetingId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading('Speakers'),
        speakersAsync.when(
          loading: () => const AppCard(
            child: SizedBox(
              height: 40,
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ),
          ),
          error: (error, _) => AppCard(
            child: Text(_describeLoadError('speakers', error), style: const TextStyle(color: AppColors.danger)),
          ),
          data: (speakers) {
            if (speakers.isEmpty) {
              return AppCard(
                child: Text(
                  widget.noSpeechDetected
                      ? 'The voice wasn\'t recorded clearly enough to detect any speakers -- '
                          'try recording again closer to the microphone, or in a quieter spot.'
                      : 'No speakers detected yet -- processing may still be running.',
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
              );
            }
            _promptForUnmatchedSpeakers(speakers);
            return AppCard(
              child: Column(
                children: [
                  for (final (index, speaker) in speakers.indexed) ...[
                    if (index > 0) const Divider(height: 24, color: AppColors.elevatedSurface),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.elevatedSurface,
                          child: Text(
                            speaker.displayName.isNotEmpty
                                ? speaker.displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(color: AppColors.text),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            speaker.displayName,
                            style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showEnrollDialog(speaker),
                          child: Text(speaker.voiceProfileName == null ? 'Label' : 'Relabel'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// A "play sample" control for the enroll/relabel dialog -- lets the user
/// hear a short clip of this speaker's actual voice before naming them,
/// instead of guessing from a bare cluster label. Fetches (and, on the
/// backend's first request for this speaker, generates) the clip lazily,
/// only once tapped.
class _SpeakerSampleButton extends ConsumerWidget {
  const _SpeakerSampleButton({required this.meetingId, required this.clusterLabel});

  final String meetingId;
  final String clusterLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = (meetingId: meetingId, clusterLabel: clusterLabel);
    final state = ref.watch(speakerSampleControllerProvider(ids));
    final controller = ref.read(speakerSampleControllerProvider(ids).notifier);

    if (state.unavailable) {
      return const Text(
        'No voice sample available yet',
        style: TextStyle(color: AppColors.secondaryText, fontStyle: FontStyle.italic),
      );
    }
    if (state.error != null) {
      return Text(
        'Could not load sample: ${state.error}',
        style: const TextStyle(color: AppColors.danger),
      );
    }

    return TextButton.icon(
      onPressed: state.isLoading ? null : controller.toggle,
      icon: state.isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            )
          : Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
      label: Text(state.isPlaying ? 'Playing...' : 'Play sample'),
    );
  }
}

class _TranscriptSection extends ConsumerWidget {
  const _TranscriptSection({required this.meetingId, required this.noSpeechDetected});
  final String meetingId;
  final bool noSpeechDetected;

  String _formatTimestamp(int ms) {
    final d = Duration(milliseconds: ms);
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transcriptAsync = ref.watch(transcriptProvider(meetingId));
    final speakersAsync = ref.watch(speakersProvider(meetingId));
    final languagesByCode = ref.watch(languagesByCodeProvider);
    final readLanguage = ref.watch(transcriptLanguageProvider(meetingId));
    final translationAsync = readLanguage == null
        ? null
        : ref.watch(
            transcriptTranslationProvider((meetingId: meetingId, language: readLanguage)),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeading('Transcript'),
        _ReadLanguagePicker(meetingId: meetingId),
        if (translationAsync != null) ...[
          const SizedBox(height: AppSpacing.xs),
          translationAsync.when(
            loading: () => const Text(
              'Translating...',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
            ),
            error: (error, _) => Text(
              'Could not translate: $error',
              style: const TextStyle(color: AppColors.danger, fontSize: 12),
            ),
            data: (_) => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        transcriptAsync.when(
          loading: () => const AppCard(
            child: SizedBox(
              height: 40,
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ),
          ),
          error: (error, _) => AppCard(
            child: Text(_describeLoadError('transcript', error), style: const TextStyle(color: AppColors.danger)),
          ),
          data: (segments) {
            if (segments.isEmpty) {
              return AppCard(
                child: Text(
                  noSpeechDetected
                      ? 'The voice wasn\'t recorded clearly enough to transcribe -- try '
                          'recording again closer to the microphone, or in a quieter spot.'
                      : 'No transcript yet -- processing may still be running, or '
                          'nothing was transcribable in this recording.',
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
              );
            }
            final speakersById = {
              for (final s in speakersAsync.valueOrNull ?? const <MeetingSpeaker>[]) s.id: s,
            };
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, segment) in segments.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            _formatTimestamp(segment.startMs),
                            style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    speakersById[segment.speakerId]?.displayName ?? 'Unknown speaker',
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (segment.language != null) ...[
                                    const SizedBox(width: AppSpacing.xs),
                                    _LanguageBadge(
                                      language: languagesByCode[segment.language],
                                      rawCode: segment.language!,
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                translationAsync?.valueOrNull?.segmentTextById[segment.id] ??
                                    segment.text,
                                style: const TextStyle(color: AppColors.text),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Lets the user pick which language to *read* this transcript in,
/// independent of what was actually spoken -- translation happens
/// on-demand (see transcriptTranslationProvider) only once a language
/// other than "Original" is picked, and the backend caches the result
/// per (meeting, language).
class _ReadLanguagePicker extends ConsumerWidget {
  const _ReadLanguagePicker({required this.meetingId});
  final String meetingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registryAsync = ref.watch(languageRegistryProvider);
    final selected = ref.watch(transcriptLanguageProvider(meetingId));
    final registry = registryAsync.valueOrNull ?? const <Language>[];
    final sorted = [...registry]..sort((a, b) => a.name.compareTo(b.name));

    return Row(
      children: [
        const Text(
          'Read in:',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
        ),
        const SizedBox(width: AppSpacing.xs),
        DropdownButton<String?>(
          value: selected,
          isDense: true,
          dropdownColor: AppColors.elevatedSurface,
          underline: const SizedBox.shrink(),
          style: const TextStyle(color: AppColors.text, fontSize: 12),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Original (as recorded)'),
            ),
            for (final language in sorted)
              DropdownMenuItem<String?>(
                value: language.code,
                child: Text(language.name),
              ),
          ],
          onChanged: registryAsync.isLoading
              ? null
              : (code) => ref.read(transcriptLanguageProvider(meetingId).notifier).state = code,
        ),
      ],
    );
  }
}

/// This segment's detected language, shown next to the speaker label so
/// a meeting that switches languages mid-recording (faster-whisper
/// detects per chunk, not per meeting) is visible rather than hidden.
/// `language` is null until the registry (GET /languages) has loaded or
/// if the code isn't in it -- falls back to the raw code either way
/// rather than hiding the information.
class _LanguageBadge extends StatelessWidget {
  const _LanguageBadge({required this.language, required this.rawCode});

  final Language? language;
  final String rawCode;

  @override
  Widget build(BuildContext context) {
    final label = language?.name ?? rawCode;
    final isExperimental = language?.isExperimental ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isExperimental ? '$label · experimental' : label,
        style: TextStyle(
          color: isExperimental ? AppColors.warning : AppColors.secondaryText,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
