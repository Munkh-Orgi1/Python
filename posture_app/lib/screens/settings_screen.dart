import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/posture_detector.dart';
import 'calibration_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _s;

  @override
  void initState() {
    super.initState();
    _s = PostureDetector.instance.settings.value;
  }

  Future<void> _save() async {
    await PostureDetector.instance.updateSettings(_s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Тохиргоо')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _section('Горим'),
          _modeToggle(),
          const SizedBox(height: 24),
          _section('Мэдрэмж — ${_s.sensitivityDegrees.toStringAsFixed(0)}°'),
          Slider(
            value: _s.sensitivityDegrees,
            min: 5,
            max: 30,
            divisions: 25,
            label: '${_s.sensitivityDegrees.toStringAsFixed(0)}°',
            onChanged: (v) => setState(() => _s.sensitivityDegrees = v),
            onChangeEnd: (_) => _save(),
          ),
          _hint('Бага утга = илүү хатуу. Их утга = илүү уян.'),
          const SizedBox(height: 24),
          _section('Анхааруулгын саатал — ${_s.alertDelaySeconds} сек'),
          Slider(
            value: _s.alertDelaySeconds.toDouble(),
            min: 1,
            max: 15,
            divisions: 14,
            label: '${_s.alertDelaySeconds}s',
            onChanged: (v) =>
                setState(() => _s.alertDelaySeconds = v.toInt()),
            onChangeEnd: (_) => _save(),
          ),
          _hint('Хэдэн секунд муу posture-д байсны дараа vibrate хийх.'),
          const SizedBox(height: 24),
          _section('Чичиргээний хүч — ${_s.vibrationDurationMs} мс'),
          Slider(
            value: _s.vibrationDurationMs.toDouble(),
            min: 100,
            max: 1500,
            divisions: 14,
            label: '${_s.vibrationDurationMs}ms',
            onChanged: (v) =>
                setState(() => _s.vibrationDurationMs = v.toInt()),
            onChangeEnd: (_) => _save(),
          ),
          const SizedBox(height: 32),
          _section('Калибровк'),
          Card(
            color: const Color(0xFF1A1D23),
            child: ListTile(
              leading: Icon(
                _s.isCalibrated ? Icons.check_circle : Icons.warning,
                color:
                    _s.isCalibrated ? const Color(0xFF00C896) : Colors.orange,
              ),
              title: Text(
                _s.isCalibrated ? 'Калибрлагдсан' : 'Калибровк хийгээгүй',
              ),
              subtitle: const Text('Дахин калибровк хийх'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CalibrationScreen()),
                );
                if (ok == true) {
                  setState(() {
                    _s = PostureDetector.instance.settings.value;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 8),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          style: TextStyle(
              color: Colors.white.withOpacity(0.5), fontSize: 12),
        ),
      );

  Widget _modeToggle() {
    return Card(
      color: const Color(0xFF1A1D23),
      child: Column(
        children: [
          RadioListTile<bool>(
            value: true,
            groupValue: _s.trainingMode,
            onChanged: (v) {
              setState(() => _s.trainingMode = v ?? true);
              _save();
            },
            title: const Text('Training Mode'),
            subtitle: const Text('Vibration анхааруулгатай'),
            activeColor: const Color(0xFF00C896),
          ),
          RadioListTile<bool>(
            value: false,
            groupValue: _s.trainingMode,
            onChanged: (v) {
              setState(() => _s.trainingMode = v ?? false);
              _save();
            },
            title: const Text('Tracking Mode'),
            subtitle: const Text('Чимээгүй хянах'),
            activeColor: const Color(0xFF00C896),
          ),
        ],
      ),
    );
  }
}
