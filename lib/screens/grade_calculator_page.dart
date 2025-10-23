import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/grade_model.dart';
import '../services/grade_storage.dart';
import '../widgets/homework_field.dart';

class GradeCalculatorPage extends StatefulWidget {
  const GradeCalculatorPage({super.key});

  @override
  State<GradeCalculatorPage> createState() => _GradeCalculatorPageState();
}

class _GradeCalculatorPageState extends State<GradeCalculatorPage> {
  late GradeModel _grades;
  final GradeStorage _storage = GradeStorage();

  final TextEditingController _participationController = TextEditingController();
  final TextEditingController _presentationController = TextEditingController();
  final TextEditingController _midterm1Controller = TextEditingController();
  final TextEditingController _midterm2Controller = TextEditingController();
  final TextEditingController _finalProjectController = TextEditingController();

  double? _finalGrade;
  bool _isCalculated = false;

  @override
  void initState() {
    super.initState();
    _grades = GradeModel.defaults();
    _loadGrades();
  }

  Future<void> _loadGrades() async {
    final saved = await _storage.loadGrades();
    if (saved != null) {
      setState(() {
        _grades.copyFrom(saved);
      });
      _initControllers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Previous grades loaded!"),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      _initControllers();
    }
  }

  void _initControllers() {
    _participationController.text = _grades.participation.toStringAsFixed(0);
    _presentationController.text = _grades.presentation.toStringAsFixed(0);
    _midterm1Controller.text = _grades.midterm1.toStringAsFixed(0);
    _midterm2Controller.text = _grades.midterm2.toStringAsFixed(0);
    _finalProjectController.text = _grades.finalProject.toStringAsFixed(0);
  }

  void _calculateFinalGrade() {
    _updateGradesFromControllers();

    setState(() {
      _finalGrade = _grades.calculateFinalGrade();
      _isCalculated = true;
    });

    _storage.saveGrades(_grades);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Grade calculated and saved!"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _updateGradesFromControllers() {
    setState(() {
      _grades.participation = _toDouble(_participationController.text);
      _grades.presentation = _toDouble(_presentationController.text);
      _grades.midterm1 = _toDouble(_midterm1Controller.text);
      _grades.midterm2 = _toDouble(_midterm2Controller.text);
      _grades.finalProject = _toDouble(_finalProjectController.text);
    });
  }

  double _toDouble(String text) {
    final val = double.tryParse(text) ?? 0;
    return GradeModel.clampGrade(val);
  }

  void _addHomework() {
    if (_grades.homeworks.length < 8) {
      setState(() {
        _grades.homeworks.add(100);
      });
      _storage.saveGrades(_grades);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maximum 8 homeworks allowed")),
      );
    }
  }

  void _resetHomeworks() {
    setState(() {
      _grades.homeworks = [100, 100, 100, 100];
    });
    _storage.saveGrades(_grades);
  }

  void _resetAll() {
    setState(() {
      _grades = GradeModel.defaults();
      _finalGrade = null;
      _isCalculated = false;
    });
    _initControllers();
    _storage.saveGrades(_grades);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("All grades reset to default")),
    );
  }

  void _onHomeworkChanged(int index, String value) {
    setState(() {
      final parsed = double.tryParse(value) ?? 0;
      _grades.homeworks[index] = GradeModel.clampGrade(parsed);
    });
    _storage.saveGrades(_grades);
  }

  void _onHomeworkRemoved(int index) {
    setState(() {
      _grades.homeworks.removeAt(index);
    });
    _storage.saveGrades(_grades);
  }

  String _getGradeLetter(double percentage) {
    if (percentage >= 97) return 'A+';
    if (percentage >= 93) return 'A';
    if (percentage >= 90) return 'A-';
    if (percentage >= 87) return 'B+';
    if (percentage >= 83) return 'B';
    if (percentage >= 80) return 'B-';
    if (percentage >= 77) return 'C+';
    if (percentage >= 73) return 'C';
    if (percentage >= 70) return 'C-';
    if (percentage >= 67) return 'D+';
    if (percentage >= 63) return 'D';
    if (percentage >= 60) return 'D-';
    return 'F';
  }

  Color _getGradeColor(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.lightGreen;
    if (percentage >= 70) return Colors.orange;
    if (percentage >= 60) return Colors.deepOrange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Final Grade Calculator"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetAll,
            tooltip: 'Reset All',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildGradeInputField("Participation & Attendance (10%)", _participationController),
            const SizedBox(height: 12),
            _buildGradeInputField("Group Presentation (10%)", _presentationController),
            const SizedBox(height: 12),
            _buildGradeInputField("Midterm Exam 1 (10%)", _midterm1Controller),
            const SizedBox(height: 12),
            _buildGradeInputField("Midterm Exam 2 (20%)", _midterm2Controller),
            const SizedBox(height: 12),
            _buildGradeInputField("Final Project (30%)", _finalProjectController),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Homework Assignments (20%)",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${_grades.homeworks.length} homework(s) added",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: List.generate(_grades.homeworks.length, (i) {
                      return HomeworkField(
                        index: i,
                        value: _grades.homeworks[i],
                        onChanged: (val) => _onHomeworkChanged(i, val),
                        onRemove: _grades.homeworks.length > 4 ? () => _onHomeworkRemoved(i) : null,
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _addHomework,
                        icon: const Icon(Icons.add),
                        label: const Text("Add Homework"),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _resetHomeworks,
                        icon: const Icon(Icons.restart_alt),
                        label: const Text("Reset to 4"),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _calculateFinalGrade,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("CALCULATE FINAL GRADE", style: TextStyle(fontSize: 16)),
            ),

            const SizedBox(height: 20),

            if (_isCalculated && _finalGrade != null)
              _buildResultsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeInputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,1})?$')),
      ],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixText: '/100',
      ),
      onChanged: (value) {
        _updateGradesFromControllers();
        _storage.saveGrades(_grades);
      },
    );
  }

  Widget _buildResultsCard() {
    final percentage = _finalGrade!;
    final letterGrade = _getGradeLetter(percentage);
    final gradeColor = _getGradeColor(percentage);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: gradeColor.withOpacity(0.1),
        border: Border.all(color: gradeColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            "Final Grade: ${percentage.toStringAsFixed(2)}%",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: gradeColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Letter Grade: $letterGrade",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: gradeColor,
            ),
          ),
          const SizedBox(height: 8),
          if (percentage >= 90)
            const Text("Excellent work!", style: TextStyle(fontStyle: FontStyle.italic))
          else if (percentage >= 80)
            const Text("Good job!", style: TextStyle(fontStyle: FontStyle.italic))
          else if (percentage >= 70)
              const Text("You passed!", style: TextStyle(fontStyle: FontStyle.italic))
            else
              const Text("Keep practicing!", style: TextStyle(fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}