import 'package:flutter/material.dart';
import '../services/posture_detector.dart';
import '../widgets/posture_gauge.dart';
import 'calibration_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _detector = PostureDetector.instance;

  Future<void> _toggle() async {
    if (_detector.isRunning.value) {
      await _detector.stop();
      return;
    }
    if (!_detector.settings.value.isCalibrated) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const CalibrationScreen()),
      );
      if (ok != true) return;
    }
    _detector.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Posture Corrector',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              setState(() {});
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _modeBadge(),
              const SizedBox(height: 28),
              _gauge(),
              const SizedBox(height: 32),
              _todayStatsRow(),
              const Spacer(),
              _startButton(),
              const SizedBox(height: 12),
              _calibrateBanner(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeBadge() {
    return ValueListenableBuilder(
      valueListenable: _detector.settings,
      builder: (_, s, __) {
        final isTraining = s.trainingMode;
        return Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: (isTraining
                    ? const Color(0xFF00C896)
                    : Colors.blueGrey)
                .withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isTraining
                    ? Icons.fitness_center
                    : Icons.visibility_outlined,
                size: 16,
                color:
                    isTraining ? const Color(0xFF00C896) : Colors.blueGrey,
              ),
              const SizedBox(width: 6),
              Text(
                isTraining ? 'TRAINING MODE' : 'TRACKING MODE',
                style: TextStyle(
                  color: isTraining
                      ? const Color(0xFF00C896)
                      : Colors.blueGrey,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _gauge() {
    return ValueListenableBuilder(
      valueListenable: _detector.tiltAngle,
      builder: (_, angle, __) {
        return ValueListenableBuilder(
          valueListenable: _detector.state,
          builder: (_, state, __) {
            return PostureGauge(
              angle: angle,
              threshold: _detector.settings.value.sensitivityDegrees,
              state: state,
            );
          },
        );
      },
    );
  }

  Widget _todayStatsRow() {
    return ValueListenableBuilder(
      valueListenable: _detector.todaySession,
      builder: (_, session, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _stat('Сайн', _fmt(session.goodSeconds),
                const Color(0xFF00C896)),
            _stat('Муу', _fmt(session.badSeconds),
                const Color(0xFFFF5A5F)),
            _stat('Анхааруулга', '${session.alertCount}',
                Colors.orangeAccent),
          ],
        );
      },
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color)),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                color: Colors.white.withOpacity(0.6), fontSize: 12)),
      ],
    );
  }

  Widget _startButton() {
    return ValueListenableBuilder(
      valueListenable: _detector.isRunning,
      builder: (_, running, __) {
        return SizedBox(
          width: double.infinity,
          height: 64,
          child: FilledButton(
            onPressed: _toggle,
            style: FilledButton.styleFrom(
              backgroundColor: running
                  ? const Color(0xFFFF5A5F)
                  : const Color(0xFF00C896),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              running ? 'STOP SESSION' : 'START SESSION',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _calibrateBanner() {
    return ValueListenableBuilder(
      valueListenable: _detector.settings,
      builder: (_, s, __) {
        if (s.isCalibrated) {
          return TextButton.icon(
            icon: const Icon(Icons.tune, size: 16),
            label: const Text('Дахин калибровк'),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CalibrationScreen()),
              );
              setState(() {});
            },
          );
        }
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Эхлээд калибровк хийгээрэй',
                  style: TextStyle(color: Colors.orange, fontSize: 13),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _fmt(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) return '${h}ц${m}м';
    if (m > 0) return '${m}м${s}с';
    return '${s}с';
  }
}
