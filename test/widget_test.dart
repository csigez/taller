import 'package:flutter_test/flutter_test.dart';

import 'package:taller/main.dart';

void main() {
  testWidgets('TallerApp displays the placeholder Home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TallerApp());
    await tester.pumpAndSettle();

    expect(find.text('Költségvetés app'), findsOneWidget);
  });
}
