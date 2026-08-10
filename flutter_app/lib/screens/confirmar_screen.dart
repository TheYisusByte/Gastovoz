import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';
import 'editar_screen.dart';

class ConfirmarScreen extends StatelessWidget {
  const ConfirmarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final gasto = provider.gastoDetectado;

    if (gasto == null) {
      return const Scaffold(
        body: Center(child: Text('No hay gasto detectado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gasto Detectado'),
        centerTitle: true,
        backgroundColor: Constantes.colorFondo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Constantes.colorTarjeta,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _FilaGasto(
                      icono: Icons.payments_outlined,
                      titulo: 'Monto',
                      valor: Formateo.moneda(gasto.monto),
                    ),
                    _FilaGasto(
                      icono: Constantes.iconosCategoria[gasto.categoria] ?? Icons.help_outline,
                      titulo: 'Categoría',
                      valor: gasto.categoria,
                    ),
                    _FilaGasto(
                      icono: Icons.credit_card,
                      titulo: 'Método de pago',
                      valor: gasto.metodoPago,
                    ),
                    _FilaGasto(
                      icono: Icons.notes,
                      titulo: 'Descripción',
                      valor: gasto.descripcion,
                    ),
                    _FilaGasto(
                      icono: Icons.calendar_today,
                      titulo: 'Fecha',
                      valor: Formateo.fecha(gasto.fecha),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final exito = await provider.guardarDetectado(gasto);
                      if (context.mounted) {
                        if (exito) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gasto guardado correctamente')),
                          );
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(provider.error ?? 'Error al guardar')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Constantes.colorPrimario,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Confirmar',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EditarScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Constantes.colorPrimario),
                    ),
                    child: const Text(
                      'Editar',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaGasto extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const _FilaGasto({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icono, size: 28, color: Constantes.colorPrimario),
          const SizedBox(width: 12),
          Text(
            '$titulo: ',
            style: const TextStyle(color: Constantes.colorTextoSecundario),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
