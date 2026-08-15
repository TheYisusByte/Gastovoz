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
    return Container(
      decoration: const BoxDecoration(
        color: Constantes.colorFondoSuperior,
        border: Border(
          top: BorderSide(color: Constantes.colorBorde, width: 0.5),
        ),
      ),
      child: NavigationBar(
        selectedIndex: indiceActual,
        onDestinationSelected: onChanged,
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Constantes.colorPrimario.withValues(alpha: 0.1),
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Constantes.colorPrimario,
            );
          }
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Constantes.colorTextoTerciario,
          );
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: Constantes.colorTextoTerciario),
            selectedIcon: Icon(Icons.home_rounded, color: Constantes.colorPrimario),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, color: Constantes.colorTextoTerciario),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: Constantes.colorPrimario),
            label: 'Historial',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined, color: Constantes.colorTextoTerciario),
            selectedIcon: Icon(Icons.bar_chart_rounded, color: Constantes.colorPrimario),
            label: 'Estadísticas',
          ),
        ],
      ),
    );
  }
}
