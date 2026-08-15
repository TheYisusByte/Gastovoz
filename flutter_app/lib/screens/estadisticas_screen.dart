import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';

class EstadisticasScreen extends StatelessWidget {
  const EstadisticasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          children: [
            const Text(
              'Estadísticas',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Constantes.colorTextoPrimario,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Resumen de tus gastos',
              style: TextStyle(
                fontSize: 14,
                color: Constantes.colorTextoTerciario,
              ),
            ),
            const SizedBox(height: 24),
            const _HeroCard(),
            const SizedBox(height: 12),
            const _FilaStats(),
            const SizedBox(height: 12),
            const _PorCategoria(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final total = provider.estadisticas?.totalMes ?? 0;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: Constantes.gradientePrimario,
        borderRadius: BorderRadius.circular(24),
        boxShadow: Constantes.sombraPrimaria,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total del mes',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0x990F0E0C),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Formateo.moneda(total),
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F0E0C),
              letterSpacing: -1.5,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaStats extends StatelessWidget {
  const _FilaStats();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final stats = provider.estadisticas;
    final totalGastos = stats?.totalGastos ?? 0;
    final categoria = stats?.categoriaPrincipal ?? 'N/A';
    final color = Constantes.coloresCategoria[categoria] ?? Constantes.colorTextoTerciario;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icono: Icons.receipt_long_rounded,
            etiqueta: 'Gastos',
            valor: '$totalGastos',
            color: Constantes.colorPrimario,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icono: Constantes.iconosCategoria[categoria] ?? Icons.category_rounded,
            etiqueta: 'Principal',
            valor: categoria,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color color;

  const _StatCard({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, size: 18, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Constantes.colorTextoPrimario,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            style: const TextStyle(
              fontSize: 12,
              color: Constantes.colorTextoTerciario,
            ),
          ),
        ],
      ),
    );
  }
}

class _PorCategoria extends StatelessWidget {
  const _PorCategoria();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final mapa = provider.estadisticas?.gastosPorCategoria ?? {};

    if (mapa.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Constantes.colorTarjeta,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Constantes.colorBorde, width: 0.5),
        ),
        child: const Center(
          child: Text(
            'Sin datos este mes',
            style: TextStyle(color: Constantes.colorTextoTerciario),
          ),
        ),
      );
    }

    final ordenadas = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maximo = ordenadas.first.value;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Por categoría',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Constantes.colorTextoPrimario,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 18),
          ...ordenadas.map((entrada) {
            final categoria = entrada.key;
            final monto = entrada.value.round();
            final porcentaje = maximo > 0 ? (entrada.value / maximo) : 0.0;
            final icono = Constantes.iconosCategoria[categoria] ?? Icons.help_outline;
            final color = Constantes.coloresCategoria[categoria] ?? Constantes.colorTextoTerciario;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icono, size: 14, color: color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          categoria,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Constantes.colorTextoSecundario,
                          ),
                        ),
                      ),
                      Text(
                        Formateo.moneda(monto),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Constantes.colorTextoPrimario,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: porcentaje,
                      minHeight: 5,
                      backgroundColor: Constantes.colorBorde,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
