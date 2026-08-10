import 'package:flutter/material.dart';

import '../config/constantes.dart';
import '../models/gasto.dart';
import '../services/formateo.dart';

class TarjetaGasto extends StatelessWidget {
  final Gasto gasto;
  final VoidCallback onTap;
  final VoidCallback onEliminar;

  const TarjetaGasto({
    super.key,
    required this.gasto,
    required this.onTap,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final icono = Constantes.iconosCategoria[gasto.categoria] ?? Icons.help_outline;
    final color = Constantes.coloresCategoria[gasto.categoria] ?? Constantes.colorTextoTerciario;

    return Card(
      color: Constantes.colorTarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icono, color: color),
        ),
        title: Text(
          gasto.descripcion,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${gasto.categoria} · ${Formateo.fecha(gasto.fecha)}',
          style: const TextStyle(color: Constantes.colorTextoSecundario),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Formateo.moneda(gasto.monto),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              gasto.metodoPago,
              style: const TextStyle(
                fontSize: 11,
                color: Constantes.colorTextoTerciario,
              ),
            ),
            GestureDetector(
              onTap: onEliminar,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Eliminar',
                  style: TextStyle(fontSize: 12, color: Color(0xFFf87171)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
