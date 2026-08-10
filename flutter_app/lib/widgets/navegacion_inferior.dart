import 'package:flutter/material.dart';

import '../config/constantes.dart';

class NavegacionInferior extends StatelessWidget {
  final int indiceActual;
  final ValueChanged<int> onChanged;

  const NavegacionInferior({
    super.key,
    required this.indiceActual,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: indiceActual,
      onDestinationSelected: onChanged,
      backgroundColor: Constantes.colorTarjeta,
      indicatorColor: Constantes.colorPrimario.withValues(alpha: 0.3),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home, color: Constantes.colorPrimario),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long, color: Constantes.colorPrimario),
          label: 'Historial',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart, color: Constantes.colorPrimario),
          label: 'Estadísticas',
        ),
      ],
    );
  }
}
