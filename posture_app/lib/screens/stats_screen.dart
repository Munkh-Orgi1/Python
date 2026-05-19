import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/posture_session.dart';
import '../services/storage_service.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = StorageService.instance.recentSessions(7);

    final totalGood =
        sessions.fold<int>(0, (sum, s) => sum + s.goodSeconds);
    final totalBad =
        sessions.fold<int>(0, (sum, s) => sum + s.badSeconds);
    final totalAlerts =
        sessions.fold<int>(0, (sum, s) => sum + s.alertCount);
    final avgScore = sessions.isEmpty
        ? 0
        : (sessions.map((s) => s.score).reduce((a, b) => a + b) /
                sessions.length *
                100)
            .round();

    return Scaffold(
      appBar: AppBar(title: const Text('Статистик')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              _statCard(
                'Дундаж оноо',
                '$avgScore%',
                const Color(0xFF00C896),
                Icons.trending_up,
              ),
              const SizedBox(width: 12),
              _statCard(
                'Анхааруулга',
                '$totalAlerts',
                const Color(0xFFFF5A5F),
                Icons.notifications_active,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard(
                'Сайн posture',
                _formatDuration(totalGood),
                const Color(0xFF00C896),
                Icons.check_circle,
              ),
              const SizedBox(width: 12),
              _statCard(
                'Муу posture',
                _formatDuration(totalBad),
                const Color(0xFFFF5A5F),
                Icons.warning,
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            '7 ХОНОГИЙН ХАНДЛАГА',
            style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Container(
            height: 220,
            padding: const EdgeInsets.fromLTRB(8, 24, 16, 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D23),
              borderRadius: BorderRadius.circular(16),
            ),
            child: _buildChart(sessions),
          ),
          const SizedBox(height: 24),
          const Text(
            'ӨДРИЙН ТАЙЛАН',
            style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...sessions.reversed.map(_dayRow),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1D23),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.6), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayRow(PostureSession s) {
    final date = DateFormat('E, MMM d').format(DateTime.parse(s.dateKey));
    final pct = (s.score * 100).round();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D23),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(date,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: s.score,
                minHeight: 8,
                backgroundColor: Colors.white.withOpacity(0.08),
                color: const Color(0xFF00C896),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 48,
            child: Text(
              '$pct%',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<PostureSession> sessions) {
    return BarChart(
      BarChartData(
        maxY: 100,
        gridData: FlGridData(
          show: true,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (_) => FlLine(
              color: Colors.white.withOpacity(0.05), strokeWidth: 1),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              reservedSize: 30,
              getTitlesWidget: (v, _) => Text(
                '${v.toInt()}',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.4), fontSize: 10),
              ),
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= sessions.length) {
                  return const SizedBox();
                }
                final d = DateTime.parse(sessions[i].dateKey);
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat('E').format(d),
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4), fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (int i = 0; i < sessions.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: sessions[i].score * 100,
                color: const Color(0xFF00C896),
                width: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ]),
        ],
      ),
    );
  }

  static String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (h > 0) return '${h}ц ${m}м';
    return '${m}м';
  }
}
