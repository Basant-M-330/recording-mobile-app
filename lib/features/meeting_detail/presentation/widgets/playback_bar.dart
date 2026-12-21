import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../application/meeting_detail_providers.dart';

class PlaybackBar extends ConsumerWidget {
  const PlaybackBar({super.key, required this.audioId});

  final String audioId;

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackControllerProvider(audioId));
    final controller = ref.read(playbackControllerProvider(audioId).notifier);

    if (state.isLoading) {
      return const AppCard(
        child: SizedBox(
          height: 48,
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        ),
      );
    }

    if (state.unavailable) {
      return const AppCard(
        child: Text(
          'Audio isn\'t ready for playback yet.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
      );
    }

    if (state.error != null) {
      return AppCard(
        child: Text(
          'Could not load audio: ${state.error}',
          style: const TextStyle(color: AppColors.danger),
        ),
      );
    }

    final duration = state.duration ?? Duration.zero;
    final position = state.position > duration ? duration : state.position;

    return AppCard(
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              state.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: AppColors.primary,
              size: 40,
            ),
            onPressed: controller.togglePlay,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Slider(
                  value: position.inMilliseconds.toDouble().clamp(
                        0,
                        duration.inMilliseconds.toDouble().clamp(1, double.infinity),
                      ),
                  max: duration.inMilliseconds.toDouble().clamp(1, double.infinity),
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.elevatedSurface,
                  onChanged: (value) =>
                      controller.seek(Duration(milliseconds: value.round())),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(position),
                        style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                      ),
                      Text(
                        _formatDuration(duration),
                        style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
