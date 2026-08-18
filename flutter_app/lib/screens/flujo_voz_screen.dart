import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/flujo_voz_provider.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';
import 'confirmar_screen.dart';

class FlujoVozScreen extends StatefulWidget {
  const FlujoVozScreen({super.key});

  @override
  State<FlujoVozScreen> createState() => _FlujoVozScreenState();
}

class _FlujoVozScreenState extends State<FlujoVozScreen>
    with SingleTickerProviderStateMixin {
  final _controladorTexto = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _temporizador;
  late AnimationController _animacionPulso;

  @override
  void initState() {
    super.initState();
    _animacionPulso = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    _controladorTexto.dispose();
    _focusNode.dispose();
    _animacionPulso.dispose();
    super.dispose();
  }

  void _iniciarGrabacion(FlujoVozProvider flujo) async {
    await flujo.iniciarGrabacion();
    if (!mounted) return;

    if (flujo.grabando) {
      _animacionPulso.repeat(reverse: true);
      _temporizador = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        flujo.incrementarSegundos();
      });
    }
  }

  void _detenerGrabacion(FlujoVozProvider flujo) async {
    _temporizador?.cancel();
    _animacionPulso.stop();
    _animacionPulso.reset();
    await flujo.detenerGrabacion();
    if (!mounted) return;

    if (flujo.pasoActual == PasoFlujo.subMetodoPago) {
      _mostrarSelectorBilletera(flujo);
    } else if (flujo.pasoActual == PasoFlujo.completado) {
      _navegarConfirmar(flujo);
    }
  }

  void _enviarTexto(FlujoVozProvider flujo) async {
    if (_controladorTexto.text.trim().isEmpty) return;
    await flujo.procesarTextoManual(_controladorTexto.text);
    _controladorTexto.clear();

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

  void _mostrarSelectorBilletera(FlujoVozProvider flujo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Constantes.colorTarjeta,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Constantes.colorBorde,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '¿Cuál billetera digital?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Constantes.colorTextoPrimario,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Selecciona la que usaste para pagar',
                  style: TextStyle(
                    fontSize: 13,
                    color: Constantes.colorTextoTerciario,
                  ),
                ),
                const SizedBox(height: 20),
                ...Constantes.billeterasDigitales.map((billetera) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        flujo.seleccionarSubMetodoPago(billetera);
                        _navegarConfirmar(flujo);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Constantes.colorTarjetaElevada,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Constantes.colorBorde,
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          billetera,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Constantes.colorTextoPrimario,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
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
                        flujo.reiniciar();
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                        child: Column(
                          children: [
                            const SizedBox(height: 32),
                            _PasoIcono(paso: flujo.pasoActual),
                            const SizedBox(height: 28),
                            Text(
                              flujo.preguntaActual,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Constantes.colorTextoPrimario,
                                letterSpacing: -0.5,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              flujo.hintPaso,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Constantes.colorTextoTerciario,
                              ),
                            ),
                            const SizedBox(height: 40),
                            _MicButton(
                              flujo: flujo,
                              animacion: _animacionPulso,
                              onIniciar: () => _iniciarGrabacion(flujo),
                              onDetener: () => _detenerGrabacion(flujo),
                            ),
                            const SizedBox(height: 24),
                            if (flujo.error != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Constantes.colorError.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Constantes.colorError.withValues(alpha: 0.2),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline,
                                        color: Constantes.colorError, size: 18),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        flujo.error!,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Constantes.colorError,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (flujo.grabando)
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Constantes.colorPrimario.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Constantes.colorError,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        flujo.textoEscuchando.isNotEmpty
                                            ? flujo.textoEscuchando.trim()
                                            : 'Escuchando...',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontStyle: flujo.textoEscuchando.isEmpty
                                              ? FontStyle.italic
                                              : FontStyle.normal,
                                          color: Constantes.colorTextoSecundario,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            _CampoTexto(
                              controlador: _controladorTexto,
                              focusNode: _focusNode,
                              hint: 'Escribe tu respuesta',
                              onEnviar: () => _enviarTexto(flujo),
                            ),
                            const SizedBox(height: 24),
                            _ResumenPasos(flujo: flujo),
                            const SizedBox(height: 24),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onCerrar,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Constantes.colorTarjeta,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Constantes.colorBorde, width: 0.5),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Constantes.colorTextoSecundario,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$paso de $total',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Constantes.colorTextoTerciario,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(total, (i) {
              final activo = i < paso;
              final actual = i == paso - 1;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  height: 3,
                  margin: i < total - 1 ? const EdgeInsets.only(right: 4) : null,
                  decoration: BoxDecoration(
                    color: activo
                        ? Constantes.colorPrimario
                        : Constantes.colorBorde,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: actual
                        ? [
                            BoxShadow(
                              color: Constantes.colorPrimario.withValues(alpha: 0.4),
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
            color: const Color(0xFF0F0E0C),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Constantes.colorTextoTerciario,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  final FlujoVozProvider flujo;
  final Animation<double> animacion;
  final VoidCallback onIniciar;
  final VoidCallback onDetener;

  const _MicButton({
    required this.flujo,
    required this.animacion,
    required this.onIniciar,
    required this.onDetener,
  });

  @override
  Widget build(BuildContext context) {
    final grabando = flujo.grabando;
    final inicializando = flujo.inicializando;
    final colorFondo = grabando ? const Color(0xFFEF4444) : Constantes.colorPrimario;

    final contenido = GestureDetector(
      onTap: flujo.procesando || inicializando
          ? null
          : grabando
              ? onDetener
              : onIniciar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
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
                    ? [const Color(0xFFEF4444), const Color(0xFFDC2626)]
                    : [const Color(0xFFFCD34D), const Color(0xFFF59E0B)],
          ),
          boxShadow: [
            BoxShadow(
              color: colorFondo.withValues(alpha: 0.35),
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
                  color: Color(0xFF0F0E0C),
                ),
              )
            : Icon(
                grabando ? Icons.mic_rounded : Icons.mic_none_rounded,
                size: 36,
                color: const Color(0xFF0F0E0C),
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

class _CampoTexto extends StatelessWidget {
  final TextEditingController controlador;
  final FocusNode focusNode;
  final String hint;
  final VoidCallback onEnviar;

  const _CampoTexto({
    required this.controlador,
    required this.focusNode,
    required this.hint,
    required this.onEnviar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.edit_rounded,
            size: 17,
            color: Constantes.colorPrimario.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controlador,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onEnviar(),
              style: const TextStyle(
                fontSize: 15,
                color: Constantes.colorTextoPrimario,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Constantes.colorTextoTerciario,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onEnviar,
            child: Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: Constantes.gradientePrimario,
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                size: 18,
                color: Color(0xFF0F0E0C),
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
    final items = <_ItemResumo>[
      if (flujo.respuestaDescripcion.isNotEmpty)
        _ItemResumo(
          icono: Icons.shopping_bag_rounded,
          etiqueta: 'Qué',
          valor: flujo.respuestaDescripcion,
          color: Constantes.coloresCategoria[flujo.categoriaDetectada],
        ),
      if (flujo.respuestaMonto > 0)
        _ItemResumo(
          icono: Icons.payments_rounded,
          etiqueta: 'Cuánto',
          valor: Formateo.moneda(flujo.respuestaMonto),
          color: Constantes.colorPrimario,
        ),
      if (flujo.respuestaMetodoPago.isNotEmpty &&
          flujo.respuestaMetodoPago != 'Desconocido')
        _ItemResumo(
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
        const Text(
          'Detectado',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Constantes.colorTextoTerciario,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        ...items,
      ],
    );
  }
}

class _ItemResumo extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color? color;

  const _ItemResumo({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? Constantes.colorPrimario;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: itemColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icono, size: 16, color: itemColor),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Constantes.colorTextoTerciario,
                ),
              ),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 14,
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
