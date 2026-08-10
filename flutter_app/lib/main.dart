import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/constantes.dart';
import 'providers/gastos_provider.dart';
import 'providers/grabacion_provider.dart';
import 'screens/estadisticas_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/inicio_screen.dart';
import 'services/voz_service.dart';
import 'widgets/navegacion_inferior.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await VozService.inicializar();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GastosProvider()),
        ChangeNotifierProxyProvider<GastosProvider, GrabacionProvider>(
          create: (context) => GrabacionProvider(context.read<GastosProvider>()),
          update: (context, gastos, anterior) =>
              anterior ?? GrabacionProvider(gastos),
        ),
      ],
      child: const GastoVozApp(),
    ),
  );
}

class GastoVozApp extends StatelessWidget {
  const GastoVozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GastoVoz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Constantes.colorPrimario,
          secondary: Constantes.colorPrimarioOscuro,
          surface: Constantes.colorTarjeta,
          onSurface: Constantes.colorTextoPrimario,
          onPrimary: Colors.white,
        ),
        scaffoldBackgroundColor: Constantes.colorFondo,
        fontFamily: 'Inter',
      ),
      home: const PantallaPrincipal(),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indice = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GastosProvider>().cargarDatosIniciales();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      const InicioScreen(),
      const HistorialScreen(),
      const EstadisticasScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: pantallas,
      ),
      bottomNavigationBar: NavegacionInferior(
        indiceActual: _indice,
        onChanged: (indice) => setState(() => _indice = indice),
      ),
    );
  }
}
