import 'dart:async';
import 'package:flutter/material.dart';
import '../services/posture_detector.dart';

class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({super.key});

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  int _countdown = 5;
  Timer? _timer;
  bool _running = false;

  void _start() {
    setState(() {
      _running = true;
      _countdown = 5;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      setState(() => _countdown--);
      if (_countdown <= 0) {
        t.cancel();
        final ok = await PostureDetector.instance.calibrate();
        if (!mounted) return;
        if (ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Calibration амжилттай боллоо ✓')),
          );
          Navigator.pop(context, true);
        } else {
          setState(() => _running = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sensor боломжгүй байна')),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Калибровк')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            const Icon(Icons.accessibility_new,
                size: 96, color: Color(0xFF00C896)),
            const SizedBox(height: 24),
            const Text(
              'Зөв байрлалыг тогтоох',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              'Утсыг цээжний халаас эсвэл нурууны бүсэнд байрлуулаад '
              'нуруугаа цэхэлж суу. Доорх товчийг дараад '
              '$_countdown секунд хөдөлгөөнгүй байна уу.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            if (_running)
              Center(
                child: Text(
                  '$_countdown',
                  style: const TextStyle(
                    fontSize: 96,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF00C896),
                  ),
                ),
              )
            else
              FilledButton(
                onPressed: _start,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: const Color(0xFF00C896),
                ),
                child: const Text(
                  'CALIBRATE',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
