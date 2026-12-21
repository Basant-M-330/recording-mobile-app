class MeetingSummary {
  const MeetingSummary({
    required this.overview,
    required this.decisions,
    required this.actionItems,
  });

  final String overview;
  final List<String> decisions;
  final List<String> actionItems;

  factory MeetingSummary.fromJson(Map<String, dynamic> json) {
    return MeetingSummary(
      overview: json['overview'] as String,
      decisions: (json['decisions'] as List).cast<String>(),
      actionItems: (json['action_items'] as List).cast<String>(),
    );
  }
}
