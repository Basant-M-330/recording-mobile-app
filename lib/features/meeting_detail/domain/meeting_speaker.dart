/// One diarized speaker cluster within a meeting. Never carries an
/// embedding -- the backend's MeetingSpeakerResponse never includes one
/// (it's biometric data), so there's nothing here to accidentally leak.
class MeetingSpeaker {
  const MeetingSpeaker({
    required this.id,
    required this.clusterLabel,
    required this.voiceProfileId,
    required this.voiceProfileName,
    required this.matchConfidence,
  });

  final String id;
  final String clusterLabel;
  final String? voiceProfileId;
  final String? voiceProfileName;
  final double? matchConfidence;

  /// What to show next to this speaker's lines: the enrolled name if
  /// matched/enrolled, otherwise the diarization pipeline's own anonymous
  /// label -- never a guessed name.
  String get displayName => voiceProfileName ?? clusterLabel;

  factory MeetingSpeaker.fromJson(Map<String, dynamic> json) {
    return MeetingSpeaker(
      id: json['id'] as String,
      clusterLabel: json['cluster_label'] as String,
      voiceProfileId: json['voice_profile_id'] as String?,
      voiceProfileName: json['voice_profile_name'] as String?,
      matchConfidence: (json['match_confidence'] as num?)?.toDouble(),
    );
  }
}
