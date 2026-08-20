import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';
import '../widgets/widgets_compartidos.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animControlador;
  late final Animation<double> _fadeEntrada;

  @override
  void initState() {
    super.initState();
    _animControlador = AnimationController(
      vsync: this,
      duration: Constantes.duracionLenta,
    );
    _fadeEntrada = CurvedAnimation(
      parent: _animControlador,
      curve: Curves.easeOut,
    );
    _animControlador.forward();
  }

  @override
  void dispose() {
    _animControlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Constantes.espacioL,
            Constantes.espacioM,
            Constantes.espacioL,
            0,
          ),
          children: [
            Text(
              'Estadísticas',
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoHeadline,
                fontWeight: FontWeight.w800,
                color: Constantes.colorTextoPrimario,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: Constantes.espacioXS),
            Text(
              'Resumen de tus gastos',
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoBody,
                color: Constantes.colorTextoTerciario,
              ),
            ),
            const SizedBox(height: Constantes.espacioL),
            FadeTransition(
              opacity: _fadeEntrada,
              child: Column(
                children: [
                  const _HeroCard(),
                  const SizedBox(height: Constantes.espacioS),
                  const _FilaStats(),
                  const SizedBox(height: Constantes.espacioS),
                  const _PorCategoria(),
                  const SizedBox(height: Constantes.espacioL),
                ],
              ),
            ),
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
      padding: const EdgeInsets.all(Constantes.espacioL),
      decoration: BoxDecoration(
        gradient: Constantes.gradientePrimario,
        borderRadius: BorderRadius.circular(Constantes.radioXL),
        boxShadow: Constantes.sombraPrimaria,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total del mes',
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoBody,
              fontWeight: FontWeight.w500,
              color: Constantes.colorSobrePrimarioBajo,
            ),
          ),
          const SizedBox(height: Constantes.espacioS),
          Text(
            Formateo.moneda(total),
            style: GoogleFonts.dmSans(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: Constantes.colorSobrePrimario,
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
    final color =
        Constantes.coloresCategoria[categoria] ?? Constantes.colorTextoTerciario;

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
        const SizedBox(width: Constantes.espacioS),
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
      padding: const EdgeInsets.all(Constantes.espacioM),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(Constantes.radioL),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(Constantes.espacioS),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Constantes.radioS),
            ),
            child: Icon(icono, size: 18, color: color),
          ),
          const SizedBox(height: Constantes.espacioM - 2),
          Text(
            valor,
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoTitle,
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
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoCaption,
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
      return const EstadoVacio(
        icono: Icons.pie_chart_outline_rounded,
        titulo: 'Sin datos este mes',
        subtitulo: 'Registra gastos para ver tu desglose por categoría',
      );
    }

    final ordenadas = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maximo = ordenadas.first.value;

    return Container(
      padding: const EdgeInsets.all(Constantes.espacioL),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(Constantes.radioL),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Por categoría',
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoTitle,
              fontWeight: FontWeight.w700,
              color: Constantes.colorTextoPrimario,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: Constantes.espacioM),
          ...ordenadas.map((entrada) {
            final categoria = entrada.key;
            final monto = entrada.value.round();
            final porcentaje = maximo > 0 ? (entrada.value / maximo) : 0.0;
            final icono =
                Constantes.iconosCategoria[categoria] ?? Icons.help_outline;
            final color = Constantes.coloresCategoria[categoria] ??
                Constantes.colorTextoTerciario;

            return Padding(
              padding: const EdgeInsets.only(bottom: Constantes.espacioM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(Constantes.espacioS - 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(Constantes.radioS - 2),
                        ),
                        child: Icon(icono, size: 14, color: color),
                      ),
                      const SizedBox(width: Constantes.espacioS + 2),
                      Expanded(
                        child: Text(
                          categoria,
                          style: GoogleFonts.dmSans(
                            fontSize: Constantes.tamanoBody,
                            fontWeight: FontWeight.w500,
                            color: Constantes.colorTextoSecundario,
                          ),
                        ),
                      ),
                      Text(
                        Formateo.moneda(monto),
                        style: GoogleFonts.dmSans(
                          fontSize: Constantes.tamanoBody,
                          fontWeight: FontWeight.w700,
                          color: Constantes.colorTextoPrimario,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Constantes.espacioS + 2),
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
