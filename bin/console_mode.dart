import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:path/path.dart' as p;

import '../lib/grade_service.dart';
import '../lib/export_service.dart';

void main() async {
  print('=== Console Mode ===');
  stdout.write('Enter the path to your input file (CSV, TXT, or XLSX): ');
  final inputPath = stdin.readLineSync();

  if (inputPath == null || inputPath.isEmpty) {
    print('No file path provided. Exiting.');
    exit(1);
  }

  final extension = p.extension(inputPath).toLowerCase();
  List<List<dynamic>> rows = [];

  try {
    if (extension == '.csv') {
      final content = await File(inputPath).readAsString();
      rows = const CsvToListConverter().convert(content);
    } else if (extension == '.txt') {
      final lines = await File(inputPath).readAsLines();
      rows = lines.map((line) {
        if (line.contains('\t')) return line.split('\t');
        if (line.contains(',')) return line.split(',');
        return line.split(RegExp(r'\s+'));
      }).toList();
    } else if (extension == '.xlsx') {
      final bytes = File(inputPath).readAsBytesSync();
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables.keys.first;
      rows = excel.tables[sheet]!.rows;
    } else {
      print('Unsupported file type: $extension');
      exit(1);
    }
  } catch (e) {
    print('Error reading file: $e');
    exit(1);
  }

  final graded = GradeService.process(rows);

  final outputPath = p.setExtension(inputPath, '.graded.xlsx');
  ExportService.toExcel(graded, outputPath);

  print('✅ Grades exported to $outputPath');
}