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

    final colorCategoria =
        Constantes.coloresCategoria[gasto.categoria] ?? Constantes.colorPrimario;
    final iconoCategoria =
        Constantes.iconosCategoria[gasto.categoria] ?? Icons.help_outline;

    return Scaffold(
      backgroundColor: Constantes.colorFondo,
      body: Container(
        decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Constantes.colorTarjeta,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Constantes.colorBorde, width: 0.5),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: Constantes.colorTextoSecundario,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Confirmar gasto',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Constantes.colorTextoPrimario,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 36),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                  child: Column(
                    children: [
                      // Icono grande de categoría
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorCategoria.withValues(alpha: 0.1),
                          border: Border.all(
                            color: colorCategoria.withValues(alpha: 0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          iconoCategoria,
                          size: 40,
                          color: colorCategoria,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Monto
                      Text(
                        Formateo.moneda(gasto.monto),
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: Constantes.colorTextoPrimario,
                          letterSpacing: -1.5,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Categoría badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: colorCategoria.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          gasto.categoria,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colorCategoria,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Detalles
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Constantes.colorTarjeta,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Constantes.colorBorde, width: 0.5),
                        ),
                        child: Column(
                          children: [
                            _FilaDetalle(
                              icono: Icons.credit_card_rounded,
                              titulo: 'Método de pago',
                              valor: gasto.subMetodoPago.isNotEmpty
                                  ? '${gasto.metodoPago} - ${gasto.subMetodoPago}'
                                  : gasto.metodoPago,
                            ),
                            const _Separador(),
                            _FilaDetalle(
                              icono: Icons.notes_rounded,
                              titulo: 'Descripción',
                              valor: gasto.descripcion,
                            ),
                            const _Separador(),
                            _FilaDetalle(
                              icono: Icons.calendar_today_rounded,
                              titulo: 'Fecha',
                              valor: Formateo.fecha(gasto.fecha),
                              esUltimo: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Botones de acción
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                decoration: const BoxDecoration(
                  color: Constantes.colorFondo,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditarScreen()),
                          );
                        },
                        child: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final exito = await provider.guardarDetectado(gasto);
                          if (context.mounted) {
                            if (exito) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Gasto guardado'),
                                ),
                              );
                              Navigator.pop(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(provider.error ?? 'Error al guardar'),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Confirmar'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaDetalle extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final bool esUltimo;

  const _FilaDetalle({
    required this.icono,
    required this.titulo,
    required this.valor,
    this.esUltimo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: esUltimo ? 0 : 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Constantes.colorPrimario.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icono,
              size: 18,
              color: Constantes.colorPrimario,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Constantes.colorTextoTerciario,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Constantes.colorTextoPrimario,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Constantes.colorBorde.withValues(alpha: 0.5),
      ),
    );
  }
}
