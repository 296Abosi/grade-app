import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:path/path.dart' as p;
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';

import '../lib/grade_service.dart';
import '../lib/export_service.dart';

void main() async {
  final router = Router();

  // Endpoint to upload and process file
  router.post('/upload', (Request request) async {
    final contentType = request.headers['content-type'] ?? '';
    final bytes = await request.read().expand((chunk) => chunk).toList();

    List<List<dynamic>> rows = [];

    if (contentType.contains('text/csv')) {
      final content = String.fromCharCodes(bytes);
      rows = const CsvToListConverter().convert(content);
    } else if (contentType.contains('text/plain')) {
      final content = String.fromCharCodes(bytes);
      final lines = content.split('\n');
      rows = lines.map((line) {
        // Try splitting by tab, comma, or space
        if (line.contains('\t')) return line.split('\t');
        if (line.contains(',')) return line.split(',');
        return line.split(RegExp(r'\s+'));
      }).toList();
    } else if (contentType.contains(
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')) {
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables.keys.first;
      rows = excel.tables[sheet]!.rows;
    } else {
      return Response(400, body: 'Unsupported file type');
    }

    final graded = GradeService.process(rows);

    // Export to Excel
    final outputPath = 'web/grades_output.xlsx';
    ExportService.toExcel(graded, outputPath);

    return Response.ok('File processed. Download at /grades_output.xlsx');
  });

  // Serve static files from web/ folder
  final staticHandler = createStaticHandler('web', defaultDocument: 'index.html');

  final handler = Cascade()
      .add(router)
      .add(staticHandler)
      .handler;

  final server = await io.serve(handler, 'localhost', 8080);
  print('🚀 GUI running at http://${server.address.host}:${server.port}');
}