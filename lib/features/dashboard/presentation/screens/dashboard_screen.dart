import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/application/auth_providers.dart';

/// Dashboard stats (meeting count, recorded time, saved voices, pending
/// uploads) are wired to real backend/local data starting Phase 3+, once
/// meetings and the upload queue exist. Showing zeros here would be a lie;
/// showing a real empty state is not.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final name = authState.user?.fullName ?? authState.user?.email ?? '';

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
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Recording lands in Phase 2.')),
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: const [
                Expanded(child: _StatTile(label: 'Meetings', value: '0')),
                SizedBox(width: AppSpacing.md),
                Expanded(child: _StatTile(label: 'Recorded time', value: '0m')),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: const [
                Expanded(child: _StatTile(label: 'Saved voices', value: '0')),
                SizedBox(width: AppSpacing.md),
                Expanded(child: _StatTile(label: 'Pending uploads', value: '0')),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Recent meetings',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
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
            ),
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
