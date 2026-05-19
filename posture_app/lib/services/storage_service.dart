import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/posture_session.dart';

/// Persists settings + per-day posture stats with SharedPreferences.
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const _kSettings = 'posture.settings.v1';
  static const _kSessions = 'posture.sessions.v1';

  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // ---------------- Settings ----------------

  AppSettings loadSettings() {
    final raw = _prefs.getString(_kSettings);
    if (raw == null) return AppSettings();
    try {
      return AppSettings.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_kSettings, jsonEncode(settings.toJson()));
  }

  // ---------------- Sessions ----------------

  /// Returns all sessions keyed by dateKey (YYYY-MM-DD).
  Map<String, PostureSession> loadAllSessions() {
    final raw = _prefs.getString(_kSessions);
    if (raw == null) return {};
    try {
      final Map<String, dynamic> map =
          jsonDecode(raw) as Map<String, dynamic>;
      return map.map(
        (k, v) => MapEntry(
          k,
          PostureSession.fromJson(v as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> saveAllSessions(Map<String, PostureSession> sessions) async {
    final encoded = sessions.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs.setString(_kSessions, jsonEncode(encoded));
  }

  Future<void> upsertSession(PostureSession session) async {
    final all = loadAllSessions();
    all[session.dateKey] = session;
    await saveAllSessions(all);
  }

  /// Returns last [days] of sessions in chronological order, filling gaps.
  List<PostureSession> recentSessions(int days) {
    final all = loadAllSessions();
    final today = DateTime.now();
    final result = <PostureSession>[];
    for (int i = days - 1; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      result.add(all[key] ?? PostureSession(dateKey: key));
    }
    return result;
  }
}
