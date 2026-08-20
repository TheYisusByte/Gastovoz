import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../models/gasto.dart';
import '../providers/gastos_provider.dart';
import '../providers/grabacion_provider.dart';
import '../services/formateo.dart';
import '../widgets/widgets_compartidos.dart';
import 'confirmar_screen.dart';
import 'flujo_voz_screen.dart';

class InicioScreen extends StatefulWidget {
  final VoidCallback? onVerHistorial;

  const InicioScreen({super.key, this.onVerHistorial});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen>
    with SingleTickerProviderStateMixin {
  bool _mostrarCampoTexto = false;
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
        child: FadeTransition(
          opacity: _fadeEntrada,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Constantes.espacioXL,
              Constantes.espacioM,
              Constantes.espacioXL,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Encabezado(),
                const SizedBox(height: Constantes.espacioL),
                const _ResumenRapido(),
                const SizedBox(height: Constantes.espacioXL),
                _BotonGrabar(
                  onGrabar: () {
                    HapticFeedback.mediumImpact();
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        transitionDuration: Constantes.duracionNormal,
                        pageBuilder: (_, __, ___) => const FlujoVozScreen(),
                        transitionsBuilder: (_, anim, __, child) =>
                            FadeTransition(
                          opacity: CurvedAnimation(
                            parent: anim,
                            curve: Curves.easeOut,
                          ),
                          child: child,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: Constantes.espacioM),
                _BotonesAlternar(
                  mostrarCampo: _mostrarCampoTexto,
                  onToggle: () {
                    HapticFeedback.lightImpact();
                    setState(() => _mostrarCampoTexto = !_mostrarCampoTexto);
                  },
                ),
                AnimatedSize(
                  duration: Constantes.duracionNormal,
                  curve: Curves.easeOutCubic,
                  child: _mostrarCampoTexto
                      ? Padding(
                          padding:
                              const EdgeInsets.only(top: Constantes.espacioM),
                          child: CampoEntradaVoz(
                            onEnviado: (texto) async {
                              final grabacion =
                                  context.read<GrabacionProvider>();
                              final gastos =
                                  context.read<GastosProvider>();
                              final nav = Navigator.of(context);
                              await grabacion.procesarTexto(texto);
                              if (!mounted) return;
                              if (gastos.gastoDetectado != null) {
                                setState(
                                    () => _mostrarCampoTexto = false);
                                nav.push(
                                  MaterialPageRoute(
                                    builder: (_) => const ConfirmarScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: Constantes.espacioXL),
                Consumer<GastosProvider>(
                  builder: (context, provider, _) =>
                      _UltimosGastos(
                        provider: provider,
                        onVerHistorial: widget.onVerHistorial,
                      ),
                ),
                const SizedBox(height: Constantes.espacioL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final saludo = ahora.hour < 12
        ? 'Buenos días'
        : ahora.hour < 18
            ? 'Buenas tardes'
            : 'Buenas noches';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              saludo,
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoCaption,
                color: Constantes.colorTextoTerciario,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: Constantes.espacioXS),
            Text(
              'GastoVoz',
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoHeadline,
                fontWeight: FontWeight.w700,
                color: Constantes.colorTextoPrimario,
                letterSpacing: -0.8,
                height: 1.1,
              ),
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Constantes.colorTarjeta,
            borderRadius: BorderRadius.circular(Constantes.radioM),
            border: Border.all(
              color: Constantes.colorBorde,
              width: 0.5,
            ),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            size: 22,
            color: Constantes.colorTextoSecundario,
          ),
        ),
      ],
    );
  }
}

class _ResumenRapido extends StatelessWidget {
  const _ResumenRapido();

  @override
  Widget build(BuildContext context) {
    return Consumer<GastosProvider>(
      builder: (context, provider, _) {
        final total = provider.estadisticas?.totalMes ?? 0;
        final cantidad = provider.estadisticas?.totalGastos ?? 0;
        final categoria = provider.estadisticas?.categoriaPrincipal ?? 'N/A';

        return Container(
          padding: const EdgeInsets.all(Constantes.espacioL),
          decoration: BoxDecoration(
            gradient: Constantes.gradientePrimario,
            borderRadius: BorderRadius.circular(Constantes.radioXL),
            boxShadow: Constantes.sombraPrimaria,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total del mes',
                    style: GoogleFonts.dmSans(
                      fontSize: Constantes.tamanoCaption,
                      fontWeight: FontWeight.w500,
                      color: Constantes.colorSobrePrimarioBajo,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Constantes.espacioS + 2,
                      vertical: Constantes.espacioXS,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x200F0E0C),
                      borderRadius:
                          BorderRadius.circular(Constantes.radioS),
                    ),
                    child: Text(
                      '$cantidad gastos',
                      style: GoogleFonts.dmSans(
                        fontSize: Constantes.tamanoCaption,
                        fontWeight: FontWeight.w600,
                        color: Constantes.colorSobrePrimarioMedio,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Constantes.espacioS + 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  Formateo.moneda(total),
                  style: GoogleFonts.dmSans(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    color: Constantes.colorSobrePrimario,
                    letterSpacing: -1.5,
                    height: 1.0,
                  ),
                ),
              ),
              if (categoria != 'N/A') ...[
                const SizedBox(height: Constantes.espacioS),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Más gastaste en $categoria',
                    style: GoogleFonts.dmSans(
                      fontSize: Constantes.tamanoCaption,
                      fontWeight: FontWeight.w500,
                      color: Constantes.colorSobrePrimarioBajo,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BotonGrabar extends StatefulWidget {
  final VoidCallback onGrabar;

  const _BotonGrabar({required this.onGrabar});

  @override
  State<_BotonGrabar> createState() => _BotonGrabarState();
}

class _BotonGrabarState extends State<_BotonGrabar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: Constantes.duracionRapida,
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) {
          _pressController.reverse();
          widget.onGrabar();
        },
        onTapCancel: () => _pressController.reverse(),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Constantes.colorFondoSuperior,
              border: Border.all(
                color: Constantes.colorPrimario.withValues(alpha: 0.3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Constantes.colorPrimario.withValues(alpha: 0.15),
                  blurRadius: 24,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(Constantes.espacioS),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: Constantes.gradientePrimario,
              ),
              child: const Icon(
                Icons.mic_none_rounded,
                size: 32,
                color: Constantes.colorSobrePrimario,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonesAlternar extends StatelessWidget {
  final bool mostrarCampo;
  final VoidCallback onToggle;

  const _BotonesAlternar({
    required this.mostrarCampo,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onToggle,
        child: AnimatedContainer(
          duration: Constantes.duracionRapida,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: Constantes.espacioM + 2,
            vertical: Constantes.espacioS + 2,
          ),
          decoration: BoxDecoration(
            color: mostrarCampo
                ? Constantes.colorPrimario.withValues(alpha: 0.1)
                : Constantes.colorTarjeta,
            borderRadius: BorderRadius.circular(Constantes.radioFull),
            border: Border.all(
              color: mostrarCampo
                  ? Constantes.colorPrimario.withValues(alpha: 0.3)
                  : Constantes.colorBorde,
              width: 0.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                mostrarCampo
                    ? Icons.keyboard_hide_rounded
                    : Icons.keyboard_rounded,
                size: 16,
                color: mostrarCampo
                    ? Constantes.colorPrimario
                    : Constantes.colorTextoTerciario,
              ),
              const SizedBox(width: Constantes.espacioS),
              Text(
                mostrarCampo ? 'Cerrar' : 'Escribir',
                style: GoogleFonts.dmSans(
                  fontSize: Constantes.tamanoLabel,
                  fontWeight: FontWeight.w600,
                  color: mostrarCampo
                      ? Constantes.colorPrimario
                      : Constantes.colorTextoSecundario,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UltimosGastos extends StatelessWidget {
  final GastosProvider provider;
  final VoidCallback? onVerHistorial;

  const _UltimosGastos({
    required this.provider,
    this.onVerHistorial,
  });

  @override
  Widget build(BuildContext context) {
    final ultimos = provider.gastos.take(3).toList();

    if (provider.cargandoDatosIniciales) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(Constantes.espacioXXL),
          child: CircularProgressIndicator(
            color: Constantes.colorPrimario,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (ultimos.isEmpty) {
      return const EstadoVacio(
        icono: Icons.receipt_long_rounded,
        titulo: 'Sin gastos aún',
        subtitulo: 'Toca el micrófono para registrar tu primer gasto',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recientes',
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoTitle,
                fontWeight: FontWeight.w700,
                color: Constantes.colorTextoPrimario,
                letterSpacing: -0.3,
              ),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                onVerHistorial?.call();
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: Constantes.espacioS + 4),
                minimumSize: Size.zero,
              ),
              child: Text(
                'Ver todo',
                style: GoogleFonts.dmSans(
                  fontSize: Constantes.tamanoLabel,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Constantes.espacioS),
        ...ultimos.map(
          (gasto) => TarjetaGasto(
            monto: gasto.monto,
            categoria: gasto.categoria,
            descripcion: gasto.descripcion,
            fecha: Formateo.fecha(gasto.fecha),
            metodoPago: gasto.metodoPago,
            onTap: () {
              context.read<GastosProvider>().gastoDetectado =
                  gasto.toGastoDetectado();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConfirmarScreen()),
              );
            },
            onEliminar: () async {
              final confirmar = await mostrarDialogoEliminar(context);
              if (confirmar && context.mounted) {
                context.read<GastosProvider>().eliminarGasto(gasto.id);
              }
            },
          ),
        ),
      ],
    );
  }
}
