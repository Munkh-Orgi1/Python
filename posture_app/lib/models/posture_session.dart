/// One day's posture statistics.
class PostureSession {
  final String dateKey; // YYYY-MM-DD
  int goodSeconds;
  int badSeconds;
  int alertCount;

  PostureSession({
    required this.dateKey,
    this.goodSeconds = 0,
    this.badSeconds = 0,
    this.alertCount = 0,
  });

  int get totalSeconds => goodSeconds + badSeconds;

  /// 0.0 .. 1.0 — fraction of time spent in good posture.
  double get score {
    if (totalSeconds == 0) return 1.0;
    return goodSeconds / totalSeconds;
  }

  Map<String, dynamic> toJson() => {
        'date': dateKey,
        'good': goodSeconds,
        'bad': badSeconds,
        'alerts': alertCount,
      };

  factory PostureSession.fromJson(Map<String, dynamic> json) => PostureSession(
        dateKey: json['date'] as String,
        goodSeconds: (json['good'] as num?)?.toInt() ?? 0,
        badSeconds: (json['bad'] as num?)?.toInt() ?? 0,
        alertCount: (json['alerts'] as num?)?.toInt() ?? 0,
      );
}
