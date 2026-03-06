import 'package:grade_calculator/grade_service.dart';
import 'package:test/test.dart';

void main() {
  test('calculateAverage with empty list', () {
    expect(GradeService.calculateAverage([]), 0.0);
  });

  test('calculateAverage with single grade', () {
    expect(GradeService.calculateAverage([85.0]), 85.0);
  });

  test('calculateAverage with multiple grades', () {
    expect(GradeService.calculateAverage([85.0, 90.0, 78.0]), 84.33333333333333);
  });
}
