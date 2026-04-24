import 'package:flutter_test/flutter_test.dart';

import 'package:image_analyzer/main.dart';

void main() {
  testWidgets('App renders main heading', (WidgetTester tester) async {
    await tester.pumpWidget(const ImageAnalyzerApp());

    expect(find.text('Image Analyzer'), findsOneWidget);
    expect(find.text('Analyze Image'), findsOneWidget);
  });
}
