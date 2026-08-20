import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/constantes.dart';

// ── Barra de navegación superior ──
class BarraNavegacionSuperior extends StatelessWidget {
  final String titulo;
  final VoidCallback? onVolver;
  final Widget? accionDerecha;

  const BarraNavegacionSuperior({
    super.key,
    required this.titulo,
    this.onVolver,
    this.accionDerecha,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Constantes.espacioM,
          Constantes.espacioS,
          Constantes.espacioM,
          0,
        ),
        child: SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (onVolver != null)
                Positioned(
                  left: 0,
                  child: GestureDetector(
                    onTap: onVolver,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Constantes.colorTarjeta,
                        borderRadius: BorderRadius.circular(Constantes.radioM),
                        border: Border.all(
                          color: Constantes.colorBorde,
                          width: 0.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: Constantes.colorTextoPrimario,
                      ),
                    ),
                  ),
                ),
              Text(
                titulo,
                style: GoogleFonts.dmSans(
                  fontSize: Constantes.tamanoTitle,
                  fontWeight: FontWeight.w600,
                  color: Constantes.colorTextoPrimario,
                  letterSpacing: -0.3,
                ),
              ),
              if (accionDerecha != null)
                Positioned(
                  right: 0,
                  child: accionDerecha!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Campo de entrada de texto con icono y botón de envío ──
class CampoEntradaVoz extends StatefulWidget {
  final String hintText;
  final IconData icono;
  final Function(String) onEnviado;
  final TextEditingController? controller;

  const CampoEntradaVoz({
    super.key,
    this.hintText = 'Ej: "mercado 50 mil pesos"',
    this.icono = Icons.edit_rounded,
    required this.onEnviado,
    this.controller,
  });

  @override
  State<CampoEntradaVoz> createState() => _CampoEntradaVozState();
}

class _CampoEntradaVozState extends State<CampoEntradaVoz> {
  late final TextEditingController _controlador;
  late final FocusNode _focusNode;
  bool _tieneTexto = false;

  @override
  void initState() {
    super.initState();
    _controlador = widget.controller ?? TextEditingController();
    _focusNode = FocusNode();
    _controlador.addListener(() {
      final nuevo = _controlador.text.trim().isNotEmpty;
      if (nuevo != _tieneTexto) setState(() => _tieneTexto = nuevo);
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) _controlador.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_controlador.text.trim().isEmpty) return;
    widget.onEnviado(_controlador.text.trim());
    if (widget.controller == null) _controlador.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(Constantes.radioM),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Row(
        children: [
          const SizedBox(width: Constantes.espacioM),
          Icon(
            widget.icono,
            size: 17,
            color: Constantes.colorPrimario.withValues(alpha: 0.6),
          ),
          const SizedBox(width: Constantes.espacioS + 2),
          Expanded(
            child: TextField(
              controller: _controlador,
              focusNode: _focusNode,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _enviar(),
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoBody,
                color: Constantes.colorTextoPrimario,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                hintStyle: GoogleFonts.dmSans(
                  color: Constantes.colorTextoTerciario,
                  fontSize: Constantes.tamanoBody,
                ),
              ),
            ),
          ),
          const SizedBox(width: Constantes.espacioXS),
          AnimatedContainer(
            duration: Constantes.duracionRapida,
            curve: Curves.easeOutCubic,
            width: 34,
            height: 34,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _tieneTexto ? Constantes.gradientePrimario : null,
              color: _tieneTexto ? null : Constantes.colorBorde,
            ),
            child: GestureDetector(
              onTap: _enviar,
              child: Icon(
                Icons.arrow_upward_rounded,
                size: 18,
                color: _tieneTexto
                    ? Constantes.colorSobrePrimario
                    : Constantes.colorTextoTerciario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state reutilizable ──
class EstadoVacio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;

  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Constantes.espacioXL),
      decoration: BoxDecoration(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(Constantes.radioL),
        border: Border.all(color: Constantes.colorBorde, width: 0.5),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Constantes.colorPrimario.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icono,
                size: 28,
                color: Constantes.colorPrimario.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: Constantes.espacioL),
            Text(
              titulo,
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoTitle,
                fontWeight: FontWeight.w600,
                color: Constantes.colorTextoSecundario,
              ),
            ),
            const SizedBox(height: Constantes.espacioS),
            Text(
              subtitulo,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoBody,
                color: Constantes.colorTextoTerciario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom sheet selector de lista ──
Future<T?> mostrarSelectorLista<T>({
  required BuildContext context,
  required String titulo,
  required List<T> items,
  required String Function(T) nombre,
  String? valorActual,
  Widget Function(T)? iconoPersonalizado,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: const BoxDecoration(
        color: Constantes.colorTarjetaElevada,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constantes.radioXL),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: Constantes.espacioM),
          Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: Constantes.colorBorde,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: Constantes.espacioL),
          Text(
            titulo,
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoTitle,
              fontWeight: FontWeight.w600,
              color: Constantes.colorTextoPrimario,
            ),
          ),
          const SizedBox(height: Constantes.espacioM),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(
                horizontal: Constantes.espacioM,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final esSeleccionado = nombre(item) == valorActual;
                return InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context, item);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Constantes.espacioM,
                      vertical: Constantes.espacioM,
                    ),
                    decoration: BoxDecoration(
                      color: esSeleccionado
                          ? Constantes.colorPrimario.withValues(alpha: 0.1)
                          : Colors.transparent,
                      borderRadius:
                          BorderRadius.circular(Constantes.radioS),
                    ),
                    child: Row(
                      children: [
                        if (iconoPersonalizado != null) ...[
                          iconoPersonalizado(item),
                          const SizedBox(width: Constantes.espacioM),
                        ],
                        Expanded(
                          child: Text(
                            nombre(item),
                            style: GoogleFonts.dmSans(
                              fontSize: Constantes.tamanoBody,
                              fontWeight: esSeleccionado
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: esSeleccionado
                                  ? Constantes.colorPrimario
                                  : Constantes.colorTextoPrimario,
                            ),
                          ),
                        ),
                        if (esSeleccionado)
                          const Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: Constantes.colorPrimario,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: Constantes.espacioL),
        ],
      ),
    ),
  );
}

// ── Dialogo de confirmación de eliminar ──
Future<bool> mostrarDialogoEliminar(
  BuildContext context, {
  String titulo = 'Eliminar gasto',
  String mensaje = '¿Estás seguro de que quieres eliminar este gasto?',
}) async {
  final resultado = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Constantes.colorTarjetaElevada,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constantes.radioXL),
      ),
      title: Text(
        titulo,
        style: GoogleFonts.dmSans(
          fontSize: Constantes.tamanoTitle,
          fontWeight: FontWeight.w600,
          color: Constantes.colorTextoPrimario,
        ),
      ),
      content: Text(
        mensaje,
        style: GoogleFonts.dmSans(
          fontSize: Constantes.tamanoBody,
          color: Constantes.colorTextoSecundario,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            'Cancelar',
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoBody,
              fontWeight: FontWeight.w600,
              color: Constantes.colorTextoSecundario,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context, true);
          },
          child: Text(
            'Eliminar',
            style: GoogleFonts.dmSans(
              fontSize: Constantes.tamanoBody,
              fontWeight: FontWeight.w600,
              color: Constantes.colorError,
            ),
          ),
        ),
      ],
    ),
  );
  return resultado ?? false;
}

// ── Tarjeta de gasto ──
class TarjetaGasto extends StatelessWidget {
  final int monto;
  final String categoria;
  final String descripcion;
  final String fecha;
  final String metodoPago;
  final VoidCallback? onTap;
  final VoidCallback? onEliminar;

  const TarjetaGasto({
    super.key,
    required this.monto,
    required this.categoria,
    required this.descripcion,
    required this.fecha,
    required this.metodoPago,
    this.onTap,
    this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final colorCategoria = Constantes.coloresCategoria[categoria] ??
        Constantes.colorTextoTerciario;
    final iconoCategoria = Constantes.iconosCategoria[categoria] ??
        Icons.help_outline_rounded;

    return Padding(
      padding: const EdgeInsets.only(bottom: Constantes.espacioS),
      child: Material(
        color: Constantes.colorTarjeta,
        borderRadius: BorderRadius.circular(Constantes.radioL),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Constantes.radioL),
          splashColor: Constantes.colorPrimario.withValues(alpha: 0.05),
          child: Container(
            padding: const EdgeInsets.all(Constantes.espacioM),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constantes.radioL),
              border: Border.all(
                color: Constantes.colorBorde,
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorCategoria.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(Constantes.radioM),
                  ),
                  child: Icon(
                    iconoCategoria,
                    size: 22,
                    color: colorCategoria,
                  ),
                ),
                const SizedBox(width: Constantes.espacioM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        descripcion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: Constantes.tamanoBody,
                          fontWeight: FontWeight.w500,
                          color: Constantes.colorTextoPrimario,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$categoria · $fecha',
                        style: GoogleFonts.dmSans(
                          fontSize: Constantes.tamanoCaption,
                          color: Constantes.colorTextoTerciario,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Constantes.espacioS),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatearMonto(monto),
                      style: GoogleFonts.dmSans(
                        fontSize: Constantes.tamanoBody,
                        fontWeight: FontWeight.w700,
                        color: Constantes.colorTextoPrimario,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metodoPago,
                      style: GoogleFonts.dmSans(
                        fontSize: Constantes.tamanoCaption - 1,
                        color: Constantes.colorTextoTerciario,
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

  String _formatearMonto(int monto) {
    final texto = monto.toString().replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.');
    return '\$$texto';
  }
}

// ── Chip de filtro ──
class ChipFiltro extends StatelessWidget {
  final String texto;
  final bool activo;
  final VoidCallback onTap;

  const ChipFiltro({
    super.key,
    required this.texto,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: Constantes.duracionRapida,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: Constantes.espacioM,
          vertical: Constantes.espacioS,
        ),
        decoration: BoxDecoration(
          color: activo
              ? Constantes.colorPrimario.withValues(alpha: 0.1)
              : Constantes.colorTarjeta,
          borderRadius: BorderRadius.circular(Constantes.radioFull),
          border: Border.all(
            color: activo
                ? Constantes.colorPrimario.withValues(alpha: 0.3)
                : Constantes.colorBorde,
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              texto,
              style: GoogleFonts.dmSans(
                fontSize: Constantes.tamanoLabel,
                fontWeight: FontWeight.w500,
                color: activo
                    ? Constantes.colorPrimario
                    : Constantes.colorTextoSecundario,
              ),
            ),
            if (activo) ...[
              const SizedBox(width: Constantes.espacioS),
              Icon(
                Icons.close_rounded,
                size: 14,
                color: Constantes.colorPrimario,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
