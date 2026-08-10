import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:gastovoz_app/providers/gastos_provider.dart';
import 'package:gastovoz_app/providers/grabacion_provider.dart';
import 'package:gastovoz_app/screens/inicio_screen.dart';

void main() {
  testWidgets('La pantalla de inicio se renderiza', (WidgetTester tester) async {
    final gastos = GastosProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<GastosProvider>(create: (_) => gastos),
          ChangeNotifierProxyProvider<GastosProvider, GrabacionProvider>(
            create: (context) => GrabacionProvider(context.read<GastosProvider>()),
            update: (context, gastos, anterior) =>
                anterior ?? GrabacionProvider(gastos),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: InicioScreen()),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('GastoVoz'), findsOneWidget);
  });
}
