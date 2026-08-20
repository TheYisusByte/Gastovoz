import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';
import '../widgets/widgets_compartidos.dart';
import 'editar_screen.dart';

class ConfirmarScreen extends StatefulWidget {
  const ConfirmarScreen({super.key});

  @override
  State<ConfirmarScreen> createState() => _ConfirmarScreenState();
}

class _ConfirmarScreenState extends State<ConfirmarScreen>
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
              BarraNavegacionSuperior(
                titulo: 'Confirmar gasto',
                onVolver: () => Navigator.pop(context),
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeEntrada,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      Constantes.espacioL,
                      Constantes.espacioXL,
                      Constantes.espacioL,
                      0,
                    ),
                    child: Column(
                      children: [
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
                        const SizedBox(height: Constantes.espacioL),
                        Text(
                          Formateo.moneda(gasto.monto),
                          style: GoogleFonts.dmSans(
                            fontSize: Constantes.tamanoDisplay,
                            fontWeight: FontWeight.w800,
                            color: Constantes.colorTextoPrimario,
                            letterSpacing: -1.5,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: Constantes.espacioS + 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Constantes.espacioS + 4,
                            vertical: Constantes.espacioXS,
                          ),
                          decoration: BoxDecoration(
                            color: colorCategoria.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(Constantes.radioFull),
                          ),
                          child: Text(
                            gasto.categoria,
                            style: GoogleFonts.dmSans(
                              fontSize: Constantes.tamanoLabel,
                              fontWeight: FontWeight.w600,
                              color: colorCategoria,
                            ),
                          ),
                        ),
                        const SizedBox(height: Constantes.espacioXL),
                        Container(
                          padding: const EdgeInsets.all(Constantes.espacioL),
                          decoration: BoxDecoration(
                            color: Constantes.colorTarjeta,
                            borderRadius: BorderRadius.circular(Constantes.radioL),
                            border: Border.all(
                              color: Constantes.colorBorde,
                              width: 0.5,
                            ),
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
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(
                  Constantes.espacioL,
                  Constantes.espacioM,
                  Constantes.espacioL,
                  Constantes.espacioXXL,
                ),
                decoration: const BoxDecoration(color: Constantes.colorFondo),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EditarScreen(),
                            ),
                          );
                        },
                        child: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: Constantes.espacioS + 4),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          HapticFeedback.mediumImpact();
                          final exito =
                              await provider.guardarDetectado(gasto);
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
                                  content: Text(
                                    provider.error ?? 'Error al guardar',
                                  ),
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
      padding: EdgeInsets.only(bottom: esUltimo ? 0 : Constantes.espacioM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(Constantes.espacioS),
            decoration: BoxDecoration(
              color: Constantes.colorPrimario.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(Constantes.radioS),
            ),
            child: Icon(
              icono,
              size: 18,
              color: Constantes.colorPrimario,
            ),
          ),
          const SizedBox(width: Constantes.espacioM - 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: GoogleFonts.dmSans(
                    fontSize: Constantes.tamanoCaption,
                    color: Constantes.colorTextoTerciario,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: GoogleFonts.dmSans(
                    fontSize: Constantes.tamanoBody,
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
      margin: const EdgeInsets.only(bottom: Constantes.espacioM),
      decoration: BoxDecoration(
        color: Constantes.colorBorde.withValues(alpha: 0.5),
      ),
    );
  }
}
