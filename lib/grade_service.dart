import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';

class GradeService {
  static double calculateAverage(List<double> grades) {
    if (grades.isEmpty) return 0.0;
    return grades.reduce((a, b) => a + b) / grades.length;
  }

  static List<List<dynamic>> process(List<List<dynamic>> rows) {
    final header = ['Name', 'Score', 'Grade'];
    final results = <List<dynamic>>[header];

    for (var i = 1; i < rows.length; i++) {
      final name = rows[i][0];
      final score = int.tryParse(rows[i][1].toString()) ?? 0;
      final grade = _assignGrade(score);
      results.add([name, score, grade]);
    }
    return results;
  }

  static String _assignGrade(int score) {
    if (score >= 80) return 'A';
    if (score >= 70) return 'B+';
    if (score >= 60) return 'B';
    if (score >= 55) return 'C+';
    if (score >= 50) return 'C';
    if (score >= 45) return 'D+';
    if (score >= 40) return 'D';
    return 'F';
  }
}