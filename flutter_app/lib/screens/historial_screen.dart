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

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mis Gastos',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: _buscarController,
                  onChanged: (_) => _aplicarBusqueda(),
                  decoration: InputDecoration(
                    hintText: 'Buscar...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Constantes.colorTarjeta,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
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
                ? const Center(child: CircularProgressIndicator())
                : gastos.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay gastos registrados',
                          style: TextStyle(color: Constantes.colorTextoTerciario),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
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
    );
  }

  void _confirmarEliminar(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: const Text('¿Estás seguro de eliminar este gasto?'),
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
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        DropdownButton<String>(
          value: provider.categoriaSeleccionada.isEmpty
              ? null
              : provider.categoriaSeleccionada,
          hint: const Text('Todas categorías'),
          items: provider.categorias
              .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
              .toList(),
          onChanged: (valor) {
            provider.aplicarFiltros(categoria: valor ?? '');
          },
        ),
        DropdownButton<String>(
          value: provider.metodoPagoSeleccionado.isEmpty
              ? null
              : provider.metodoPagoSeleccionado,
          hint: const Text('Todos métodos'),
          items: provider.metodosPago
              .map((met) => DropdownMenuItem(value: met, child: Text(met)))
              .toList(),
          onChanged: (valor) {
            provider.aplicarFiltros(metodoPago: valor ?? '');
          },
        ),
      ],
    );
  }
}
