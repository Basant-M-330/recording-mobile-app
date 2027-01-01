import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../meetings/application/meetings_providers.dart';
import '../../../voice_library/application/voice_library_providers.dart';

/// Meeting count, recorded time and pending uploads are wired to the local
/// database (Phase 2). "Saved voices" is wired to the real backend voice
/// library (Phase 5) — falls back to 0 while loading or offline rather
/// than showing a fabricated number.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _formatMinutes(int totalMs) {
    final minutes = (totalMs / 60000).round();
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final name = authState.user?.fullName ?? authState.user?.email ?? '';

    final meetingsCount = ref.watch(completedMeetingsCountProvider).valueOrNull ?? 0;
    final totalMs = ref.watch(totalRecordedMsProvider).valueOrNull ?? 0;
    final pendingUploads = ref.watch(pendingUploadsCountProvider).valueOrNull ?? 0;
    final recentMeetings = ref.watch(dashboardRecentMeetingsProvider).valueOrNull ?? const [];
    final savedVoices = ref.watch(voiceProfilesProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('MeetMind AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Log out',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              'Welcome back${name.isNotEmpty ? ', $name' : ''}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Start meeting',
              onPressed: () => context.push('/recording'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: _StatTile(label: 'Meetings', value: '$meetingsCount')),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _StatTile(label: 'Recorded time', value: _formatMinutes(totalMs))),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/voice-library'),
                    child: _StatTile(label: 'Saved voices', value: '$savedVoices'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _StatTile(label: 'Pending uploads', value: '$pendingUploads')),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent meetings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (recentMeetings.isNotEmpty)
                  TextButton(
                    onPressed: () => context.push('/meetings'),
                    child: const Text('See all'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (recentMeetings.isEmpty)
              const AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.calendar_today_outlined, color: AppColors.secondaryText),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'No meetings yet',
                      style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Start your first meeting to see it here.',
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              )
            else
              for (final (index, meeting) in recentMeetings.take(3).indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.sm),
                _RecentMeetingCard(meeting: meeting),
              ],
          ],
        ),
      ),
    );
  }
}

class _RecentMeetingCard extends StatelessWidget {
  const _RecentMeetingCard({required this.meeting});

  final LocalMeeting meeting;

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return isToday ? 'Today, $time' : '${dt.month}/${dt.day}/${dt.year}, $time';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/meetings/${meeting.id}'),
      borderRadius: BorderRadius.circular(16),
      child: AppCard(
        child: Row(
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
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.secondaryText),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(color: AppColors.text, fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.secondaryText)),
        ],
      ),
    );
  }
}
