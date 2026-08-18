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

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icono, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gasto.descripcion,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Constantes.colorTextoPrimario,
                          letterSpacing: -0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Constantes.colorTextoTerciario.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            gasto.categoria,
                            style: const TextStyle(
                              color: Constantes.colorTextoTerciario,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Constantes.colorTextoTerciario.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            Formateo.fecha(gasto.fecha),
                            style: const TextStyle(
                              color: Constantes.colorTextoTerciario,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formateo.moneda(gasto.monto),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Constantes.colorTextoPrimario,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      gasto.subMetodoPago.isNotEmpty
                          ? '${gasto.metodoPago} - ${gasto.subMetodoPago}'
                          : gasto.metodoPago,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Constantes.colorTextoTerciario,
                      ),
                    ),
                    GestureDetector(
                      onTap: onEliminar,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Eliminar',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Constantes.colorError.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
