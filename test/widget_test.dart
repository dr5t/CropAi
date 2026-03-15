import 'package:flutter_test/flutter_test.dart';
import 'package:cropai/main.dart';

void main() {
  testWidgets('CropAI app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CropAIApp());
    await tester.pump();
  });
}
