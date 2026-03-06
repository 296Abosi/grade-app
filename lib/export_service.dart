import 'dart:io';
import 'package:excel/excel.dart';

class ExportService {
  static void toExcel(List<List<dynamic>> data, String outputPath) {
    final excel = Excel.createExcel();
    final sheet = excel['Grades'];

    for (var row in data) {
      List<CellValue?> cellRow = row.map((cell) {
        if (cell is String) return TextCellValue(cell);
        if (cell is num) return DoubleCellValue(cell.toDouble());
        return TextCellValue(cell.toString());
      }).toList();
      sheet.appendRow(cellRow);
    }

    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(outputPath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);
    }
  }
}