/// User-tunable preferences. Mirrors Upright Go 2 settings.
class AppSettings {
  /// Tilt threshold in degrees — beyond this is "bad posture".
  double sensitivityDegrees;

  /// Seconds of bad posture before vibration fires.
  int alertDelaySeconds;

  /// Vibration duration in ms.
  int vibrationDurationMs;

  /// Training (vibrate) vs Tracking (silent) mode.
  bool trainingMode;

  /// Calibration baseline values (gravity vector when posture is correct).
  double? baselineX;
  double? baselineY;
  double? baselineZ;

  AppSettings({
    this.sensitivityDegrees = 12.0,
    this.alertDelaySeconds = 3,
    this.vibrationDurationMs = 400,
    this.trainingMode = true,
    this.baselineX,
    this.baselineY,
    this.baselineZ,
  });

  bool get isCalibrated =>
      baselineX != null && baselineY != null && baselineZ != null;

  Map<String, dynamic> toJson() => {
        'sensitivity': sensitivityDegrees,
        'delay': alertDelaySeconds,
        'vibMs': vibrationDurationMs,
        'training': trainingMode,
        'bx': baselineX,
        'by': baselineY,
        'bz': baselineZ,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        sensitivityDegrees:
            (json['sensitivity'] as num?)?.toDouble() ?? 12.0,
        alertDelaySeconds: (json['delay'] as num?)?.toInt() ?? 3,
        vibrationDurationMs: (json['vibMs'] as num?)?.toInt() ?? 400,
        trainingMode: json['training'] as bool? ?? true,
        baselineX: (json['bx'] as num?)?.toDouble(),
        baselineY: (json['by'] as num?)?.toDouble(),
        baselineZ: (json['bz'] as num?)?.toDouble(),
      );
}
