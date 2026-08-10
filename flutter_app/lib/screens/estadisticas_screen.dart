import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';

class EstadisticasScreen extends StatelessWidget {
  const EstadisticasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Gastos del mes',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const _TarjetaTotal(),
          const SizedBox(height: 12),
          const _TarjetaCategoriaPrincipal(),
          const SizedBox(height: 12),
          const _TarjetaTotalGastos(),
          const SizedBox(height: 12),
          const _PorCategoria(),
        ],
      ),
    );
  }
}

class _TarjetaTotal extends StatelessWidget {
  const _TarjetaTotal();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final total = provider.estadisticas?.totalMes ?? 0;

    return _Tarjeta(
      child: Column(
        children: [
          const Text(
            'Total',
            style: TextStyle(color: Constantes.colorTextoSecundario),
          ),
          const SizedBox(height: 4),
          Text(
            Formateo.moneda(total),
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _TarjetaCategoriaPrincipal extends StatelessWidget {
  const _TarjetaCategoriaPrincipal();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final stats = provider.estadisticas;
    final categoria = stats?.categoriaPrincipal ?? 'N/A';
    final monto = stats?.montoCategoriaPrincipal ?? 0;
    final icono = Constantes.iconosCategoria[categoria] ?? Icons.help_outline;
    final color = Constantes.coloresCategoria[categoria] ?? Constantes.colorTextoTerciario;

    return _Tarjeta(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.2),
            child: Icon(icono, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Categoría principal',
                style: TextStyle(
                  fontSize: 12,
                  color: Constantes.colorTextoSecundario,
                ),
              ),
              Text(
                categoria,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                Formateo.moneda(monto),
                style: const TextStyle(color: Constantes.colorTextoSecundario),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TarjetaTotalGastos extends StatelessWidget {
  const _TarjetaTotalGastos();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final total = provider.estadisticas?.totalGastos ?? 0;

    return _Tarjeta(
      child: Row(
        children: [
          const Icon(Icons.receipt_long, color: Constantes.colorPrimario),
          const SizedBox(width: 12),
          Text('Total de gastos: '),
          Text(
            '$total',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
      return const Center(
        child: Text(
          'No hay gastos este mes',
          style: TextStyle(color: Constantes.colorTextoTerciario),
        ),
      );
    }

    final ordenadas = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maximo = ordenadas.first.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: ordenadas.map((entrada) {
        final categoria = entrada.key;
        final monto = entrada.value.round();
        final porcentaje = maximo > 0 ? (entrada.value / maximo) * 100 : 0.0;
        final icono = Constantes.iconosCategoria[categoria] ?? Icons.help_outline;
        final color = Constantes.coloresCategoria[categoria] ?? Constantes.colorTextoTerciario;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(icono, size: 18, color: color),
                      const SizedBox(width: 6),
                      Text(categoria),
                    ],
                  ),
                  Text(
                    Formateo.moneda(monto),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: porcentaje / 100,
                  minHeight: 8,
                  backgroundColor: Constantes.colorBorde,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  final Widget child;

  const _Tarjeta({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Constantes.colorTarjeta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
