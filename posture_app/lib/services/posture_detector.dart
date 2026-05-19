import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

import '../models/app_settings.dart';
import '../models/posture_session.dart';
import 'storage_service.dart';

enum PostureState { unknown, good, bad }

/// Core posture engine. Reads accelerometer, computes tilt vs the
/// calibrated baseline, fires vibration on sustained bad posture, and
/// accumulates per-day stats.
class PostureDetector {
  PostureDetector._();
  static final PostureDetector instance = PostureDetector._();

  // ---- Public reactive state ----
  final ValueNotifier<bool> isRunning = ValueNotifier(false);
  final ValueNotifier<PostureState> state =
      ValueNotifier(PostureState.unknown);
  final ValueNotifier<double> tiltAngle = ValueNotifier(0.0); // degrees
  final ValueNotifier<AppSettings> settings = ValueNotifier(AppSettings());
  final ValueNotifier<PostureSession> todaySession =
      ValueNotifier(PostureSession(dateKey: _todayKey()));

  // ---- Internal ----
  StreamSubscription<AccelerometerEvent>? _accelSub;
  Timer? _ticker;

  // Smoothed accelerometer reading (low-pass).
  double _smX = 0, _smY = 0, _smZ = 0;
  bool _hasSample = false;

  // Bad-posture accumulator (seconds).
  double _badStreak = 0;
  bool _alertedThisStreak = false;

  // ---- Lifecycle ----

  void loadFromStorage() {
    settings.value = StorageService.instance.loadSettings();
    final today = StorageService.instance
            .loadAllSessions()[_todayKey()] ??
        PostureSession(dateKey: _todayKey());
    todaySession.value = today;
  }

  Future<void> updateSettings(AppSettings s) async {
    settings.value = s;
    await StorageService.instance.saveSettings(s);
  }

  /// Capture current sensor reading as the "good posture" baseline.
  /// Returns true when a sample is available.
  Future<bool> calibrate() async {
    // Wait briefly for first sample if needed.
    final completer = Completer<bool>();
    if (_hasSample) {
      completer.complete(true);
    } else {
      late StreamSubscription<AccelerometerEvent> sub;
      sub = accelerometerEvents.listen((e) {
        _smX = e.x;
        _smY = e.y;
        _smZ = e.z;
        _hasSample = true;
        sub.cancel();
        completer.complete(true);
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (!completer.isCompleted) {
          sub.cancel();
          completer.complete(false);
        }
      });
    }

    final ok = await completer.future;
    if (!ok) return false;

    final s = settings.value;
    s.baselineX = _smX;
    s.baselineY = _smY;
    s.baselineZ = _smZ;
    await updateSettings(s);
    return true;
  }

  void start() {
    if (isRunning.value) return;
    if (!settings.value.isCalibrated) return;

    _badStreak = 0;
    _alertedThisStreak = false;

    _accelSub = accelerometerEvents.listen(_onAccel);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    isRunning.value = true;
  }

  Future<void> stop() async {
    await _accelSub?.cancel();
    _accelSub = null;
    _ticker?.cancel();
    _ticker = null;
    isRunning.value = false;
    state.value = PostureState.unknown;
    await StorageService.instance.upsertSession(todaySession.value);
  }

  // ---- Sensor handling ----

  void _onAccel(AccelerometerEvent e) {
    // Low-pass filter to remove jitter.
    const alpha = 0.15;
    if (!_hasSample) {
      _smX = e.x;
      _smY = e.y;
      _smZ = e.z;
      _hasSample = true;
    } else {
      _smX = _smX * (1 - alpha) + e.x * alpha;
      _smY = _smY * (1 - alpha) + e.y * alpha;
      _smZ = _smZ * (1 - alpha) + e.z * alpha;
    }

    final s = settings.value;
    if (!s.isCalibrated) return;

    final angle = _angleBetween(
      _smX, _smY, _smZ,
      s.baselineX!, s.baselineY!, s.baselineZ!,
    );
    tiltAngle.value = angle;

    final isBad = angle > s.sensitivityDegrees;
    state.value = isBad ? PostureState.bad : PostureState.good;
  }

  /// Once-a-second accumulator + vibration trigger.
  void _onTick() {
    final cur = todaySession.value;
    final newDateKey = _todayKey();
    final session = cur.dateKey == newDateKey
        ? cur
        : PostureSession(dateKey: newDateKey);

    if (state.value == PostureState.bad) {
      session.badSeconds += 1;
      _badStreak += 1;

      final s = settings.value;
      if (!_alertedThisStreak &&
          _badStreak >= s.alertDelaySeconds &&
          s.trainingMode) {
        _fireAlert();
        _alertedThisStreak = true;
        session.alertCount += 1;
      }
    } else if (state.value == PostureState.good) {
      session.goodSeconds += 1;
      _badStreak = 0;
      _alertedThisStreak = false;
    }

    todaySession.value = PostureSession(
      dateKey: session.dateKey,
      goodSeconds: session.goodSeconds,
      badSeconds: session.badSeconds,
      alertCount: session.alertCount,
    );

    // Persist every 10 seconds to avoid wear.
    if (session.totalSeconds % 10 == 0) {
      StorageService.instance.upsertSession(todaySession.value);
    }
  }

  Future<void> _fireAlert() async {
    try {
      final hasVib = await Vibration.hasVibrator() ?? false;
      if (hasVib) {
        Vibration.vibrate(
          duration: settings.value.vibrationDurationMs,
          amplitude: 255,
        );
      }
    } catch (_) {
      // Vibration not supported (e.g. desktop/web) — silently ignore.
    }
  }

  // ---- Helpers ----

  /// Angle between two 3D vectors, in degrees.
  static double _angleBetween(
      double ax, double ay, double az, double bx, double by, double bz) {
    final dot = ax * bx + ay * by + az * bz;
    final magA = math.sqrt(ax * ax + ay * ay + az * az);
    final magB = math.sqrt(bx * bx + by * by + bz * bz);
    if (magA == 0 || magB == 0) return 0;
    final cos = (dot / (magA * magB)).clamp(-1.0, 1.0);
    return math.acos(cos) * 180.0 / math.pi;
  }

  static String _todayKey() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
