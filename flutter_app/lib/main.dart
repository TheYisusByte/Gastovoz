import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Constantes.colorFondo,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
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
          secondary: Constantes.colorPrimarioClaro,
          surface: Constantes.colorTarjeta,
          onSurface: Constantes.colorTextoPrimario,
          onPrimary: Color(0xFF0F0E0C),
          error: Constantes.colorError,
        ),
        scaffoldBackgroundColor: Constantes.colorFondo,
        fontFamily: 'Inter',
        cardTheme: CardThemeData(
          color: Constantes.colorTarjeta,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Constantes.colorBorde, width: 0.5),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Constantes.colorFondo,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Constantes.colorTextoPrimario,
            letterSpacing: -0.3,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Constantes.colorFondoSuperior,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Constantes.colorBorde, width: 0.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Constantes.colorBorde, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Constantes.colorPrimario, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Constantes.colorError, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          hintStyle: const TextStyle(
            color: Constantes.colorTextoTerciario,
            fontSize: 15,
          ),
          labelStyle: const TextStyle(
            color: Constantes.colorTextoTerciario,
            fontSize: 15,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Constantes.colorPrimario,
            foregroundColor: const Color(0xFF0F0E0C),
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Constantes.colorTextoPrimario,
            side: const BorderSide(color: Constantes.colorBorde, width: 1),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Constantes.colorPrimario,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: Constantes.colorTarjetaElevada,
          contentTextStyle: const TextStyle(
            color: Constantes.colorTextoPrimario,
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Constantes.colorTarjetaElevada,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          titleTextStyle: const TextStyle(
            color: Constantes.colorTextoPrimario,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          contentTextStyle: const TextStyle(
            color: Constantes.colorTextoSecundario,
            fontSize: 15,
          ),
        ),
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
      VozService.inicializar();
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
