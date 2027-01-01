/// One entry from the backend's language registry (GET /languages) --
/// the single source of truth for which languages this product can
/// transcribe and how well-evaluated each one actually is. Never
/// hardcoded here a second time; see backend app/core/languages.py.
class Language {
  const Language({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.script,
    required this.transcriptionStatus,
    required this.knownLimitations,
  });

  /// The id transcript segments' `language` field matches against.
  final String code;
  final String name;
  final String? nativeName;
  final String script;

  /// "production_verified" | "experimental" | "unsupported".
  final String transcriptionStatus;
  final String? knownLimitations;

  bool get isProductionVerified => transcriptionStatus == 'production_verified';
  bool get isExperimental => transcriptionStatus == 'experimental';

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      code: json['code'] as String,
      name: json['name'] as String,
      nativeName: json['native_name'] as String?,
      script: json['script'] as String,
      transcriptionStatus: json['transcription_status'] as String,
      knownLimitations: json['known_limitations'] as String?,
    );
  }
}
