import 'package:flutter/material.dart';
import 'database_helper.dart';

class LogActivityScreen extends StatefulWidget {
  const LogActivityScreen({super.key});

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  final _typeController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();

  Future<void> _saveWorkout() async {
    final type = _typeController.text;
    final duration = int.tryParse(_durationController.text);
    final calories = int.tryParse(_caloriesController.text);

    if (type.isEmpty || duration == null || calories == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields correctly.'))
      );
      return;
    }

    String today = DateTime.now().toIso8601String().split('T')[0];
    await DatabaseHelper.instance.logWorkout(type, duration, calories, today);

    if (!mounted) return;

    _typeController.clear();
    _durationController.clear();
    _caloriesController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Success'),
        content: const Text('Workout logged and progress updated!'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121214),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
                'Log New Workout',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)
            ),
            const SizedBox(height: 24),
            _buildTextField(_typeController, 'Workout Type (e.g., Running, Swimming)', TextInputType.text),
            _buildTextField(_durationController, 'Duration (minutes)', TextInputType.number),
            _buildTextField(_caloriesController, 'Calories Burned (kcal)', TextInputType.number),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ADE80),
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _saveWorkout,
              child: const Text('Save Workout', style: TextStyle(color: Color(0xFF121214), fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, TextInputType type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        keyboardType: type,
        textAlign: TextAlign.start,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFF1e1e24),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}