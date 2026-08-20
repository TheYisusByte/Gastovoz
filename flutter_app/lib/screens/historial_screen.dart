import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../widgets/widgets_compartidos.dart';
import 'editar_screen.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen>
    with SingleTickerProviderStateMixin {
  Timer? _debounce;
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
    _debounce?.cancel();
    _animControlador.dispose();
    super.dispose();
  }

  void _aplicarBusqueda(String texto) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<GastosProvider>().aplicarFiltros(busqueda: texto.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final gastos = provider.gastosFiltrados;

    return Container(
      decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Constantes.espacioL,
                Constantes.espacioM,
                Constantes.espacioL,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Historial',
                    style: GoogleFonts.dmSans(
                      fontSize: Constantes.tamanoHeadline,
                      fontWeight: FontWeight.w800,
                      color: Constantes.colorTextoPrimario,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: Constantes.espacioM),
                  CampoEntradaVoz(
                    hintText: 'Buscar gastos...',
                    icono: Icons.search_rounded,
                    onEnviado: (texto) => _aplicarBusqueda(texto),
                  ),
                  const SizedBox(height: Constantes.espacioS + 4),
                  _FiltrosCategoria(provider: provider),
                ],
              ),
            ),
            Expanded(
              child: FadeTransition(
                opacity: _fadeEntrada,
                child: provider.cargandoDatosIniciales
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Constantes.colorPrimario,
                          strokeWidth: 2,
                        ),
                      )
                    : gastos.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(Constantes.espacioL),
                            child: EstadoVacio(
                              icono: Icons.search_off_rounded,
                              titulo: 'Sin resultados',
                              subtitulo:
                                  'No se encontraron gastos con estos filtros',
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              Constantes.espacioL,
                              Constantes.espacioS + 4,
                              Constantes.espacioL,
                              0,
                            ),
                            itemCount: gastos.length,
                            itemBuilder: (context, indice) {
                              final gasto = gastos[indice];
                              return TarjetaGasto(
                                monto: gasto.monto,
                                categoria: gasto.categoria,
                                descripcion: gasto.descripcion,
                                fecha: '${gasto.categoria} · ${gasto.fecha}',
                                metodoPago: gasto.subMetodoPago.isNotEmpty
                                    ? '${gasto.metodoPago} - ${gasto.subMetodoPago}'
                                    : gasto.metodoPago,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  provider.cargarGastoParaEditar(gasto.id);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const EditarScreen(),
                                    ),
                                  );
                                },
                                onEliminar: () async {
                                  HapticFeedback.lightImpact();
                                  final confirmar =
                                      await mostrarDialogoEliminar(context);
                                  if (confirmar && context.mounted) {
                                    provider.eliminarGasto(gasto.id);
                                  }
                                },
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltrosCategoria extends StatelessWidget {
  final GastosProvider provider;

  const _FiltrosCategoria({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ChipFiltro(
            texto: provider.categoriaSeleccionada.isEmpty
                ? 'Todas'
                : provider.categoriaSeleccionada,
            activo: provider.categoriaSeleccionada.isNotEmpty,
            onTap: () => _mostrarSelectorCategoria(context),
          ),
          const SizedBox(width: Constantes.espacioS),
          ChipFiltro(
            texto: provider.metodoPagoSeleccionado.isEmpty
                ? 'Todos'
                : provider.metodoPagoSeleccionado,
            activo: provider.metodoPagoSeleccionado.isNotEmpty,
            onTap: () => _mostrarSelectorMetodo(context),
          ),
          if (provider.categoriaSeleccionada.isNotEmpty ||
              provider.metodoPagoSeleccionado.isNotEmpty) ...[
            const SizedBox(width: Constantes.espacioS),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                provider.aplicarFiltros(
                  categoria: '',
                  metodoPago: '',
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Constantes.espacioS + 4,
                ),
                decoration: BoxDecoration(
                  color: Constantes.colorError.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(Constantes.radioFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Constantes.colorError,
                    ),
                    const SizedBox(width: Constantes.espacioXS),
                    Text(
                      'Limpiar',
                      style: GoogleFonts.dmSans(
                        fontSize: Constantes.tamanoLabel,
                        fontWeight: FontWeight.w600,
                        color: Constantes.colorError,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _mostrarSelectorCategoria(BuildContext context) async {
    HapticFeedback.lightImpact();
    final provider = context.read<GastosProvider>();
    final seleccion = await mostrarSelectorLista<String>(
      context: context,
      titulo: 'Categoría',
      items: provider.categorias,
      nombre: (c) => c,
      valorActual: provider.categoriaSeleccionada,
      iconoPersonalizado: (c) => Icon(
        Constantes.iconosCategoria[c] ?? Icons.help_outline,
        size: 20,
        color: Constantes.coloresCategoria[c] ?? Constantes.colorTextoTerciario,
      ),
    );
    if (seleccion != null && context.mounted) {
      provider.aplicarFiltros(categoria: seleccion);
    }
  }

  Future<void> _mostrarSelectorMetodo(BuildContext context) async {
    HapticFeedback.lightImpact();
    final provider = context.read<GastosProvider>();
    final seleccion = await mostrarSelectorLista<String>(
      context: context,
      titulo: 'Método de pago',
      items: provider.metodosPago,
      nombre: (m) => m,
      valorActual: provider.metodoPagoSeleccionado,
    );
    if (seleccion != null && context.mounted) {
      provider.aplicarFiltros(metodoPago: seleccion);
    }
  }
}
