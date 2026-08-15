import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../widgets/tarjeta_gasto.dart';
import 'editar_screen.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final _buscarController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _buscarController.dispose();
    super.dispose();
  }

  void _aplicarBusqueda() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final provider = context.read<GastosProvider>();
      provider.aplicarFiltros(busqueda: _buscarController.text.trim());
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Historial',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Constantes.colorTextoPrimario,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Constantes.colorTarjeta,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Constantes.colorBorde, width: 0.5),
                    ),
                    child: TextField(
                      controller: _buscarController,
                      onChanged: (_) => _aplicarBusqueda(),
                      style: const TextStyle(
                        color: Constantes.colorTextoPrimario,
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Buscar gastos...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: Constantes.colorTextoTerciario,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FiltrosCategoria(provider: provider),
                ],
              ),
            ),
            Expanded(
              child: provider.cargandoDatosIniciales
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Constantes.colorPrimario,
                        strokeWidth: 2,
                      ),
                    )
                  : gastos.isEmpty
                      ? Center(
                          child: Container(
                            margin: const EdgeInsets.all(40),
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              color: Constantes.colorTarjeta,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Constantes.colorBorde, width: 0.5),
                            ),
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
                                    Icons.search_off_rounded,
                                    size: 28,
                                    color: Constantes.colorPrimario.withValues(alpha: 0.4),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Sin resultados',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Constantes.colorTextoSecundario,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'No se encontraron gastos',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Constantes.colorTextoTerciario,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          itemCount: gastos.length,
                          itemBuilder: (context, indice) {
                            final gasto = gastos[indice];
                            return TarjetaGasto(
                              gasto: gasto,
                              onTap: () {
                                provider.cargarGastoParaEditar(gasto.id);
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const EditarScreen(),
                                  ),
                                );
                              },
                              onEliminar: () => _confirmarEliminar(context, gasto.id),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: const Text('¿Estás seguro de que quieres eliminar este gasto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<GastosProvider>().eliminarGasto(id);
            },
            style: TextButton.styleFrom(
              foregroundColor: Constantes.colorError,
            ),
            child: const Text('Eliminar'),
          ),
        ],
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
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _ChipFiltro(
            etiqueta: provider.categoriaSeleccionada.isEmpty
                ? 'Todas'
                : provider.categoriaSeleccionada,
            activo: provider.categoriaSeleccionada.isNotEmpty,
            onTap: () => _mostrarSelectorCategoria(context, provider),
          ),
          const SizedBox(width: 8),
          _ChipFiltro(
            etiqueta: provider.metodoPagoSeleccionado.isEmpty
                ? 'Todos'
                : provider.metodoPagoSeleccionado,
            activo: provider.metodoPagoSeleccionado.isNotEmpty,
            onTap: () => _mostrarSelectorMetodo(context, provider),
          ),
          if (provider.categoriaSeleccionada.isNotEmpty ||
              provider.metodoPagoSeleccionado.isNotEmpty) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => provider.aplicarFiltros(
                categoria: '',
                metodoPago: '',
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Constantes.colorError.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Constantes.colorError,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Limpiar',
                      style: TextStyle(
                        fontSize: 13,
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

  void _mostrarSelectorCategoria(BuildContext context, GastosProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Constantes.colorTarjetaElevada,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Constantes.colorBorde,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Categoría',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Constantes.colorTextoPrimario,
              ),
            ),
            const SizedBox(height: 16),
            ...provider.categorias.map((cat) => ListTile(
                  title: Text(
                    cat,
                    style: const TextStyle(color: Constantes.colorTextoPrimario),
                  ),
                  trailing: provider.categoriaSeleccionada == cat
                      ? const Icon(Icons.check_rounded, color: Constantes.colorPrimario)
                      : null,
                  onTap: () {
                    provider.aplicarFiltros(categoria: cat);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _mostrarSelectorMetodo(BuildContext context, GastosProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Constantes.colorTarjetaElevada,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Constantes.colorBorde,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Método de pago',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Constantes.colorTextoPrimario,
              ),
            ),
            const SizedBox(height: 16),
            ...provider.metodosPago.map((met) => ListTile(
                  title: Text(
                    met,
                    style: const TextStyle(color: Constantes.colorTextoPrimario),
                  ),
                  trailing: provider.metodoPagoSeleccionado == met
                      ? const Icon(Icons.check_rounded, color: Constantes.colorPrimario)
                      : null,
                  onTap: () {
                    provider.aplicarFiltros(metodoPago: met);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  const _ChipFiltro({
    required this.etiqueta,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: activo
              ? Constantes.colorPrimario.withValues(alpha: 0.1)
              : Constantes.colorTarjeta,
          borderRadius: BorderRadius.circular(100),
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
              etiqueta,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: activo
                    ? Constantes.colorPrimario
                    : Constantes.colorTextoSecundario,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: activo
                  ? Constantes.colorPrimario
                  : Constantes.colorTextoTerciario,
            ),
          ],
        ),
      ),
    );
  }
}
