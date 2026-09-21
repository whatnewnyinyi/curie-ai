import 'package:flutter_test/flutter_test.dart';
import 'package:curie_ai/main.dart';

void main() {
  testWidgets('Curie POS loads the dashboard', (tester) async {
    await tester.pumpWidget(const CuriePosApp());
    expect(find.text('Good morning, Aung Aung'), findsOneWidget);
    expect(find.text("Today's sales"), findsOneWidget);
    expect(find.text('Yangon Branch'), findsOneWidget);
  });

  testWidgets('POS screen supports adding a product to the cart', (tester) async {
    await tester.pumpWidget(const CuriePosApp());
    await tester.tap(find.text('Point of Sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic Gold Ring'));
    await tester.pump();
    expect(find.text('Current sale'), findsOneWidget);
    expect(find.text('850,000 Ks'), findsWidgets);
  });
}
