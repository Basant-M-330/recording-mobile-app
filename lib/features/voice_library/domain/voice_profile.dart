/// A user-labeled voice enrolled from one or more meetings. Never carries
/// an embedding -- the backend's VoiceProfileResponse never includes one.
class VoiceProfile {
  const VoiceProfile({
    required this.id,
    required this.name,
    required this.sampleCount,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int sampleCount;
  final DateTime createdAt;

  factory VoiceProfile.fromJson(Map<String, dynamic> json) {
    return VoiceProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      sampleCount: json['sample_count'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
