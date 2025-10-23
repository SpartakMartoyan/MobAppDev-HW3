import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/grade_model.dart';

class GradeStorage {
  static const _key = 'grade_data';

  Future<void> saveGrades(GradeModel grades) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(grades.toJson());
      await prefs.setString(_key, jsonStr);
    } catch (e) {
      print('Error saving grades: $e');
    }
  }

  Future<GradeModel?> loadGrades() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_key);
      if (jsonStr == null) return null;
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      return GradeModel.fromJson(data);
    } catch (e) {
      print('Error loading grades: $e');
      return null;
    }
  }
}
