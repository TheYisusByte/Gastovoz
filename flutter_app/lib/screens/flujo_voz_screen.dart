import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/flujo_voz_provider.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';
import '../widgets/widgets_compartidos.dart';
import 'confirmar_screen.dart';

class FlujoVozScreen extends StatefulWidget {
  const FlujoVozScreen({super.key});

  @override
  State<FlujoVozScreen> createState() => _FlujoVozScreenState();
}

class _FlujoVozScreenState extends State<FlujoVozScreen>
    with SingleTickerProviderStateMixin {
  Timer? _temporizador;
  late final AnimationController _animPulso;

  @override
  void initState() {
    super.initState();
    _animPulso = AnimationController(
      vsync: this,
      duration: Constantes.duracionLenta,
    );
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    _animPulso.dispose();
    super.dispose();
  }

  void _iniciarGrabacion(FlujoVozProvider flujo) async {
    HapticFeedback.mediumImpact();
    await flujo.iniciarGrabacion();
    if (!mounted) return;

    if (flujo.grabando) {
      _animPulso.repeat(reverse: true);
      _temporizador = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        flujo.incrementarSegundos();
      });
    }
  }

  void _detenerGrabacion(FlujoVozProvider flujo) async {
    HapticFeedback.mediumImpact();
    _temporizador?.cancel();
    _animPulso.stop();
    _animPulso.reset();
    await flujo.detenerGrabacion();
    if (!mounted) return;

    if (flujo.pasoActual == PasoFlujo.subMetodoPago) {
      _mostrarSelectorBilletera(flujo);
    } else if (flujo.pasoActual == PasoFlujo.completado) {
      _navegarConfirmar(flujo);
    }
  }

  void _enviarTexto(FlujoVozProvider flujo, String texto) async {
    if (texto.trim().isEmpty) return;
    HapticFeedback.lightImpact();
    await flujo.procesarTextoManual(texto);
    if (!mounted) return;
    if (flujo.pasoActual == PasoFlujo.subMetodoPago) {
      _mostrarSelectorBilletera(flujo);
    } else if (flujo.pasoActual == PasoFlujo.completado) {
      _navegarConfirmar(flujo);
    }
  }

  void _navegarConfirmar(FlujoVozProvider flujo) {
    final gasto = flujo.construirGasto();
    if (gasto == null) return;

    context.read<GastosProvider>().gastoDetectado = gasto;
    flujo.reiniciar();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ConfirmarScreen()),
    );
  }

  void _mostrarSelectorBilletera(FlujoVozProvider flujo) async {
    HapticFeedback.lightImpact();
    final seleccion = await mostrarSelectorLista<String>(
      context: context,
      titulo: '¿Cuál billetera digital?',
      items: Constantes.billeterasDigitales,
      nombre: (b) => b,
    );
    if (seleccion != null && mounted) {
      flujo.seleccionarSubMetodoPago(seleccion);
      _navegarConfirmar(flujo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FlujoVozProvider(),
      child: Consumer<FlujoVozProvider>(
        builder: (context, flujo, _) {
          return Scaffold(
            backgroundColor: Constantes.colorFondo,
            body: Container(
              decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _BarraProgreso(
                      paso: flujo.pasoNumero,
                      total: flujo.totalPasos,
                      onCerrar: () {
                        HapticFeedback.lightImpact();
                        flujo.reiniciar();
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          Constantes.espacioL,
                          0,
                          Constantes.espacioL,
                          0,
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: Constantes.espacioXL),
                            _PasoIcono(paso: flujo.pasoActual),
                            const SizedBox(height: Constantes.espacioL),
                            Text(
                              flujo.preguntaActual,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: Constantes.tamanoHeadline,
                                fontWeight: FontWeight.w700,
                                color: Constantes.colorTextoPrimario,
                                letterSpacing: -0.5,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: Constantes.espacioS + 2),
                            Text(
                              flujo.hintPaso,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: Constantes.tamanoBody,
                                color: Constantes.colorTextoTerciario,
                              ),
                            ),
                            const SizedBox(height: Constantes.espacioXL),
                            _BotonMic(
                              flujo: flujo,
                              animacion: _animPulso,
                              onIniciar: () => _iniciarGrabacion(flujo),
                              onDetener: () => _detenerGrabacion(flujo),
                            ),
                            const SizedBox(height: Constantes.espacioL),
                            if (flujo.error != null)
                              _BannerError(mensaje: flujo.error!),
                            if (flujo.grabando)
                              _BannerEscuchando(
                                texto: flujo.textoEscuchando,
                              ),
                            CampoEntradaVoz(
                              hintText: 'Escribe tu respuesta',
                              onEnviado: (texto) => _enviarTexto(flujo, texto),
                            ),
                            const SizedBox(height: Constantes.espacioL),
                            _ResumenPasos(flujo: flujo),
                            const SizedBox(height: Constantes.espacioL),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BarraProgreso extends StatelessWidget {
  final int paso;
  final int total;
  final VoidCallback onCerrar;

  const _BarraProgreso({
    required this.paso,
    required this.total,
    required this.onCerrar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Constantes.espacioM,
        Constantes.espacioS,
        Constantes.espacioM,
        0,
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onCerrar,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Constantes.colorTarjeta,
                    borderRadius: BorderRadius.circular(Constantes.radioS),
                    border: Border.all(
                      color: Constantes.colorBorde,
                      width: 0.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: Constantes.colorTextoSecundario,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$paso de $total',
                style: GoogleFonts.dmSans(
                  fontSize: Constantes.tamanoLabel,
                  fontWeight: FontWeight.w600,
                  color: Constantes.colorTextoTerciario,
                ),
              ),
            ],
          ),
          const SizedBox(height: Constantes.espacioM),
          Row(
            children: List.generate(total, (i) {
              final activo = i < paso;
              final actual = i == paso - 1;
              return Expanded(
                child: AnimatedContainer(
                  duration: Constantes.duracionNormal,
                  curve: Curves.easeOutCubic,
                  height: 3,
                  margin: i < total - 1
                      ? const EdgeInsets.only(right: Constantes.espacioXS)
                      : null,
                  decoration: BoxDecoration(
                    color: activo
                        ? Constantes.colorPrimario
                        : Constantes.colorBorde,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: actual
                        ? [
                            BoxShadow(
                              color: Constantes.colorPrimario
                                  .withValues(alpha: 0.4),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PasoIcono extends StatelessWidget {
  final PasoFlujo paso;

  const _PasoIcono({required this.paso});

  @override
  Widget build(BuildContext context) {
    IconData icono;
    String etiqueta;

    switch (paso) {
      case PasoFlujo.descripcion:
        icono = Icons.shopping_bag_rounded;
        etiqueta = 'Paso 1';
        break;
      case PasoFlujo.monto:
        icono = Icons.payments_rounded;
        etiqueta = 'Paso 2';
        break;
      case PasoFlujo.metodoPago:
      case PasoFlujo.subMetodoPago:
        icono = Icons.credit_card_rounded;
        etiqueta = 'Paso 3';
        break;
      case PasoFlujo.completado:
        icono = Icons.check_rounded;
        etiqueta = 'Listo';
        break;
    }

    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: paso == PasoFlujo.completado
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4ADE80), Color(0xFF22C55E)],
                  )
                : Constantes.gradientePrimario,
            boxShadow: [
              BoxShadow(
                color: (paso == PasoFlujo.completado
                        ? const Color(0xFF4ADE80)
                        : Constantes.colorPrimario)
                    .withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            icono,
            size: 32,
            color: Constantes.colorSobrePrimario,
          ),
        ),
        const SizedBox(height: Constantes.espacioS + 4),
        Text(
          etiqueta,
          style: GoogleFonts.dmSans(
            fontSize: Constantes.tamanoCaption,
            fontWeight: FontWeight.w600,
            color: Constantes.colorTextoTerciario,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _BotonMic extends StatelessWidget {
  final FlujoVozProvider flujo;
  final Animation<double> animacion;
  final VoidCallback onIniciar;
  final VoidCallback onDetener;

  const _BotonMic({
    required this.flujo,
    required this.animacion,
    required this.onIniciar,
    required this.onDetener,
  });

  @override
  Widget build(BuildContext context) {
    final grabando = flujo.grabando;
    final inicializando = flujo.inicializando;

    final contenido = GestureDetector(
      onTap: flujo.procesando || inicializando
          ? null
          : grabando
              ? onDetener
              : onIniciar,
      child: AnimatedContainer(
        duration: Constantes.duracionNormal,
        curve: Curves.easeOutCubic,
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: inicializando
                ? [const Color(0xFF78716C), const Color(0xFF57534E)]
                : grabando
                    ? [Constantes.colorGrabando, Constantes.colorGrabandoOscuro]
                    : [Constantes.colorPrimarioClaro, Constantes.colorPrimarioOscuro],
          ),
          boxShadow: [
            BoxShadow(
              color: (grabando
                      ? Constantes.colorGrabando
                      : Constantes.colorPrimario)
                  .withValues(alpha: 0.35),
              blurRadius: grabando ? 32 : 24,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: inicializando
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Constantes.colorSobrePrimario,
                ),
              )
            : Icon(
                grabando ? Icons.mic_rounded : Icons.mic_none_rounded,
                size: 36,
                color: Constantes.colorSobrePrimario,
              ),
      ),
    );

    if (grabando) {
      return AnimatedBuilder(
        animation: animacion,
        builder: (_, child) {
          final scale = 1.0 + (animacion.value * 0.08);
          return Transform.scale(scale: scale, child: child);
        },
        child: contenido,
      );
    }

    return contenido;
  }
}

class _BannerError extends StatelessWidget {
  final String mensaje;

  const _BannerError({required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: Constantes.espacioM),
      padding: const EdgeInsets.all(Constantes.espacioM - 2),
      decoration: BoxDecoration(
        color: Constantes.colorError.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Constantes.radioM),
        border: Border.all(
          color: Constantes.colorError.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Constantes.colorError,
            size: 18,
          ),
          const SizedBox(width: Constantes.espacioM - 4),
          Expanded(
            child: Text(
              mensaje,
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoLabel,
                color: Constantes.colorError,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerEscuchando extends StatelessWidget {
  final String texto;

  const _BannerEscuchando({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: Constantes.espacioM),
      padding: const EdgeInsets.symmetric(
        horizontal: Constantes.espacioM,
        vertical: Constantes.espacioS + 4,
      ),
      decoration: BoxDecoration(
        color: Constantes.colorPrimario.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Constantes.radioS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Constantes.colorGrabando,
            ),
          ),
          const SizedBox(width: Constantes.espacioM - 4),
          Flexible(
            child: Text(
              texto.isNotEmpty ? texto.trim() : 'Escuchando...',
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoBody,
                fontStyle: texto.isEmpty ? FontStyle.italic : FontStyle.normal,
                color: Constantes.colorTextoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumenPasos extends StatelessWidget {
  final FlujoVozProvider flujo;

  const _ResumenPasos({required this.flujo});

  @override
  Widget build(BuildContext context) {
    final items = <_ItemResumen>[
      if (flujo.respuestaDescripcion.isNotEmpty)
        _ItemResumen(
          icono: Icons.shopping_bag_rounded,
          etiqueta: 'Qué',
          valor: flujo.respuestaDescripcion,
          color: Constantes.coloresCategoria[flujo.categoriaDetectada],
        ),
      if (flujo.respuestaMonto > 0)
        _ItemResumen(
          icono: Icons.payments_rounded,
          etiqueta: 'Cuánto',
          valor: Formateo.moneda(flujo.respuestaMonto),
          color: Constantes.colorPrimario,
        ),
      if (flujo.respuestaMetodoPago.isNotEmpty &&
          flujo.respuestaMetodoPago != 'Desconocido')
        _ItemResumen(
          icono: Icons.credit_card_rounded,
          etiqueta: 'Cómo',
          valor: flujo.respuestaMetodoPago,
          color: Constantes.colorPrimarioClaro,
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detectado',
          style: GoogleFonts.dmSans(
            fontSize: Constantes.tamanoCaption,
            fontWeight: FontWeight.w600,
            color: Constantes.colorTextoTerciario,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: Constantes.espacioS + 2),
        ...items,
      ],
    );
  }
}

class _ItemResumen extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color? color;

  const _ItemResumen({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? Constantes.colorPrimario;

    return Container(
      margin: const EdgeInsets.only(bottom: Constantes.espacioS),
      padding: const EdgeInsets.symmetric(
        horizontal: Constantes.espacioM - 2,
        vertical: Constantes.espacioS + 4,
      ),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(Constantes.radioS),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(Constantes.espacioS - 1),
            decoration: BoxDecoration(
              color: itemColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Constantes.radioS - 2),
            ),
            child: Icon(icono, size: 16, color: itemColor),
          ),
          const SizedBox(width: Constantes.espacioS + 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: GoogleFonts.dmSans(
                  fontSize: Constantes.tamanoCaption - 1,
                  fontWeight: FontWeight.w500,
                  color: Constantes.colorTextoTerciario,
                ),
              ),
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
        ],
      ),
    );
  }
}
