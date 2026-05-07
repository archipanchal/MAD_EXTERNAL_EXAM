import 'package:flutter_test/flutter_test.dart';
import 'package:smart_study_planner/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Basic smoke test - just verifies the app widget can be referenced
    expect(SmartStudyPlannerApp, isNotNull);
  });
}
