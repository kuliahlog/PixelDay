import 'package:flutter_test/flutter_test.dart';
import 'package:pixelday/main.dart';

void main() {
  testWidgets('PixelDayApp renders idle placeholder screen', (tester) async {
    await tester.pumpWidget(const PixelDayApp());

    expect(find.text('PixelDay'), findsOneWidget);
    expect(find.text('A Year in Pixels'), findsOneWidget);
  });
}
