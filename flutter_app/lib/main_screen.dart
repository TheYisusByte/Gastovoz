import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/gastos_provider.dart';
import 'screens/estadisticas_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/inicio_screen.dart';
import 'services/voz_service.dart';
import 'widgets/navegacion_inferior.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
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
      InicioScreen(onVerHistorial: () => setState(() => _indice = 1)),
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
