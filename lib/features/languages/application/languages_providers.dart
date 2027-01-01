import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import '../data/languages_api.dart';
import '../domain/language.dart';

final languagesApiProvider = Provider<LanguagesApi>((ref) {
  return LanguagesApi(apiClient: ref.watch(apiClientProvider));
});

/// The language registry, kept alive for the app's lifetime rather than
/// autoDispose -- it's the same static reference data for every screen
/// and every user, worth fetching once instead of refetching per visit.
final languageRegistryProvider = FutureProvider<List<Language>>((ref) {
  return ref.watch(languagesApiProvider).getLanguages();
});

/// The registry as a code -> Language lookup, once loaded. Empty map
/// while loading or on error -- callers fall back to showing the raw
/// code rather than failing the whole transcript over reference data.
final languagesByCodeProvider = Provider<Map<String, Language>>((ref) {
  final registry = ref.watch(languageRegistryProvider).valueOrNull ?? const <Language>[];
  return {for (final language in registry) language.code: language};
});
