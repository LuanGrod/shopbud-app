import 'package:flutter_test/flutter_test.dart';
import 'package:shopbud/main.dart';

void main() {
  testWidgets('Abre a tela inicial', (tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Shopbud'), findsOneWidget);
  });
}
