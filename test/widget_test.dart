import 'package:app_monedas/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra el formulario de login', (WidgetTester tester) async {
    await tester.pumpWidget(const MonedasApp());

    expect(find.text('Consulta de monedas'), findsOneWidget);
    expect(find.text('Iniciar sesion'), findsOneWidget);
  });
}
