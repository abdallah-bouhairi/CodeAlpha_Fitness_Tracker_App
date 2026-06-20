import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'dart:math';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _steps = 0;
  int _calories = 0;
  final int _stepGoal = 10000;
  final int _calorieGoal = 2500;
  final String _today = DateTime.now().toIso8601String().split('T')[0];

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final data = await DatabaseHelper.instance.getDailyData(_today);
    setState(() {
      _steps = data['steps'] ?? 0;
      _calories = data['calories_burned'] ?? 0;
    });
  }

  Future<void> _simulateSteps() async {
    await DatabaseHelper.instance.updateSteps(1500, _today);
    _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    double stepPercent = min(_steps / _stepGoal, 1.0);
    double caloriePercent = min(_calories / _calorieGoal, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFF121214),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Today\'s Activity',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: const Color(0xFF1e1e24), borderRadius: BorderRadius.circular(16)),
              child: Center(
                child: CustomPaint(
                  size: const Size(180, 180),
                  painter: MultiProgressPainter(stepPercent: stepPercent, caloriePercent: caloriePercent),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard('Calories Burned', '$_calories kcal', const Color(0xFFFB5F24)),
                _buildStatCard('Current Steps', '$_steps / $_stepGoal', const Color(0xFF4ADE80)),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _simulateSteps,
                child: const Text('🚶‍♂️ Simulate +1500 Steps', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.44,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF1e1e24), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class MultiProgressPainter extends CustomPainter {
  final double stepPercent;
  final double caloriePercent;
  MultiProgressPainter({required this.stepPercent, required this.caloriePercent});

  @override
  void paint(Canvas canvas, Size size) {
    Offset center = Offset(size.width / 2, size.height / 2);

    Paint bgPaint = Paint()..color = Colors.white10..style = PaintingStyle.stroke..strokeWidth = 14;
    canvas.drawCircle(center, 70, bgPaint);
    Paint stepsPaint = Paint()..color = const Color(0xFF4ADE80)..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 14;
    canvas.drawArc(Rect.fromCircle(center: center, radius: 70), -pi / 2, 2 * pi * stepPercent, false, stepsPaint);

    canvas.drawCircle(center, 48, bgPaint);
    Paint calPaint = Paint()..color = const Color(0xFFFB5F24)..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 14;
    canvas.drawArc(Rect.fromCircle(center: center, radius: 48), -pi / 2, 2 * pi * caloriePercent, false, calPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}