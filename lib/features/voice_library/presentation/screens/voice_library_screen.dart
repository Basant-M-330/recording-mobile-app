import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../application/voice_library_providers.dart';
import '../../domain/voice_profile.dart';

/// Enrolled voices, built up from labeling speakers on meeting detail
/// screens. Nothing here shows an embedding -- VoiceProfileResponse never
/// includes one.
class VoiceLibraryScreen extends ConsumerWidget {
  const VoiceLibraryScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, VoiceProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove voice'),
        content: Text(
          'Remove "${profile.name}"? Speakers in past meetings matched to this '
          'voice will become unlabeled again -- the transcript text itself is '
          'unaffected.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(voiceLibraryControllerProvider).deleteProfile(profile.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not remove: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilesAsync = ref.watch(voiceProfilesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Voice library')),
      body: profilesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, _) => Center(
          child: Text('Could not load voices: $error', style: const TextStyle(color: AppColors.danger)),
        ),
        data: (profiles) {
          if (profiles.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'No voices enrolled yet. Label a speaker on a meeting\'s '
                  'transcript to add one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: profiles.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final profile = profiles[index];
              return AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.elevatedSurface,
                      child: Text(
                        profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.text),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style:
                                const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${profile.sampleCount} sample${profile.sampleCount == 1 ? '' : 's'}',
                            style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.secondaryText),
                      onPressed: () => _confirmDelete(context, ref, profile),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
