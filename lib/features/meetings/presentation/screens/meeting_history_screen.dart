import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../application/meetings_providers.dart';

/// Local-only for now (Phase 2): lists whatever is in the on-device
/// database. Once Phase 3 ships meeting sync, this becomes the merged
/// local+remote view.
class MeetingHistoryScreen extends ConsumerWidget {
  const MeetingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meetingsAsync = ref.watch(recentMeetingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Meetings')),
      body: meetingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, _) => Center(
          child: Text('Could not load meetings: $error', style: const TextStyle(color: AppColors.danger)),
        ),
        data: (meetings) {
          if (meetings.isEmpty) {
            return const Center(
              child: Text('No meetings yet', style: TextStyle(color: AppColors.secondaryText)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: meetings.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _MeetingTile(meeting: meetings[index]),
          );
        },
      ),
    );
  }
}

class _MeetingTile extends StatelessWidget {
  const _MeetingTile({required this.meeting});
  final LocalMeeting meeting;

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60);
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/meetings/${meeting.id}'),
      borderRadius: BorderRadius.circular(16),
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meeting.title,
                    style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(meeting.startedAt),
                    style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                  ),
                  if (meeting.endedAt != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      _formatDuration(meeting.endedAt!.difference(meeting.startedAt)),
                      style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            _StatusChip(status: meeting.status),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (isToday) return 'Today, $time';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}, $time';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final MeetingStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      MeetingStatus.recording => ('Recording', AppColors.warning),
      MeetingStatus.completed => ('Recorded', AppColors.success),
      MeetingStatus.discarded => ('Discarded', AppColors.secondaryText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
