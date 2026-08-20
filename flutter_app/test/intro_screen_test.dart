import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gastovoz_app/screens/intro_screen.dart';
import 'package:gastovoz_app/widgets/emblema_gastovoz.dart';

void main() {
  group('IntroScreen', () {
    testWidgets('renderiza GastoVoz y by YisusByte',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: IntroScreen()),
      );

      expect(find.text('GastoVoz'), findsOneWidget);
      expect(find.text('by YisusByte'), findsOneWidget);
    });

    testWidgets('muestra el emblema vectorial de GastoVoz',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: IntroScreen()),
      );

      expect(find.byType(EmblemaGastoVoz), findsOneWidget);
    });

    testWidgets('la animación de respiración se ejecuta al avanzar el tiempo',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: IntroScreen()),
      );

      await tester.pump(const Duration(milliseconds: 500));

      final fadeFinder = find.byType(FadeTransition);
      expect(fadeFinder, findsWidgets);
    });
  });
}
