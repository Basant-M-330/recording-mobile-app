import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../meeting_detail/domain/meeting_speaker.dart';
import '../../../meeting_detail/domain/transcript_segment.dart';

/// A rolling view of the transcript as it's produced, while recording is
/// still in progress -- see RecordingController._pollLiveTranscript. Text
/// for a line appears first; its speaker (behind the "who's speaking"
/// toggle) can lag a few seconds further behind, since diarize_chunk runs
/// one step behind transcription server-side.
class LiveTranscriptPanel extends StatefulWidget {
  const LiveTranscriptPanel({
    super.key,
    required this.segments,
    required this.speakers,
    required this.showSpeakerLabels,
    required this.onToggleSpeakerLabels,
  });

  final List<TranscriptSegment> segments;
  final List<MeetingSpeaker> speakers;
  final bool showSpeakerLabels;
  final VoidCallback onToggleSpeakerLabels;

  @override
  State<LiveTranscriptPanel> createState() => _LiveTranscriptPanelState();
}

class _LiveTranscriptPanelState extends State<LiveTranscriptPanel> {
  final _scrollController = ScrollController();

  @override
  void didUpdateWidget(LiveTranscriptPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.segments.length != oldWidget.segments.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speakersById = {for (final s in widget.speakers) s.id: s};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text(
              'Live transcript',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Text(
              'Who\'s speaking',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
            ),
            Switch(
              value: widget.showSpeakerLabels,
              onChanged: (_) => widget.onToggleSpeakerLabels(),
              activeTrackColor: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: widget.segments.isEmpty
                ? const Center(
                    child: Text(
                      'Listening...',
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    itemCount: widget.segments.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final segment = widget.segments[index];
                      final speakerLabel = speakersById[segment.speakerId]?.displayName;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.showSpeakerLabels)
                            Text(
                              speakerLabel ?? (segment.speakerId == null ? '\u2026' : 'Unknown speaker'),
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Text(
                            segment.text,
                            style: const TextStyle(color: AppColors.text),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
