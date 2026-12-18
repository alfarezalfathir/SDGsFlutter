import 'package:flutter_test/flutter_test.dart';
import 'package:sdgsflutter/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SehatTrackApp());
    expect(find.text('SehatTrack SDG3 - 143'), findsOneWidget);
  });
}