import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../models/gasto.dart';
import '../models/gasto_detectado.dart';
import '../providers/gastos_provider.dart';
import '../providers/grabacion_provider.dart';
import '../services/formateo.dart';
import '../widgets/tarjeta_gasto.dart';
import 'confirmar_screen.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  void _manejarFinGrabacion(BuildContext context) async {
    final grabacion = context.read<GrabacionProvider>();
    await grabacion.detener();

    if (!context.mounted) return;

    final gastos = context.read<GastosProvider>();
    if (gastos.gastoDetectado != null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ConfirmarScreen()),
      );
    } else if (grabacion.error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(grabacion.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Encabezado(),
            const SizedBox(height: 24),
            _BotonGrabar(onFinGrabacion: () => _manejarFinGrabacion(context)),
            const SizedBox(height: 8),
            Consumer<GrabacionProvider>(
              builder: (context, grabacion, _) {
                if (grabacion.grabando) {
                  return Center(
                    child: Text(
                      'Escuchando... ${grabacion.tiempoFormateado}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 18,
                        color: Constantes.colorPrimario,
                      ),
                    ),
                  );
                }
                if (grabacion.procesando) {
                  return const Center(
                    child: Text(
                      'Procesando...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Constantes.colorTextoSecundario,
                      ),
                    ),
                  );
                }
                if (grabacion.error != null) {
                  return Center(
                    child: Text(
                      grabacion.error!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFf87171),
                      ),
                    ),
                  );
                }
                return const Center(
                  child: Text(
                    'Mantén presionado para hablar',
                    style: TextStyle(
                      fontSize: 14,
                      color: Constantes.colorTextoSecundario,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            const _EntradaManual(),
            const SizedBox(height: 24),
            Consumer<GastosProvider>(
              builder: (context, provider, _) => _UltimosGastos(provider: provider),
            ),
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    return Consumer<GastosProvider>(
      builder: (context, provider, _) {
        final total = provider.estadisticas?.totalMes ?? 0;
        return Column(
          children: [
            const Text(
              'GastoVoz',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Constantes.colorPrimario,
              ),
            ),
            const Text(
              'Registra tus gastos hablando',
              style: TextStyle(color: Constantes.colorTextoSecundario),
            ),
            const SizedBox(height: 24),
            const Text(
              '¿En qué gastaste hoy?',
              style: TextStyle(fontSize: 18, color: Constantes.colorTextoSecundario),
            ),
            Text(
              Formateo.moneda(total),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Total del mes',
              style: TextStyle(
                fontSize: 12,
                color: Constantes.colorTextoTerciario,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BotonGrabar extends StatelessWidget {
  final VoidCallback onFinGrabacion;

  const _BotonGrabar({required this.onFinGrabacion});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Consumer<GrabacionProvider>(
        builder: (context, grabacion, _) {
          final colorFondo = grabacion.grabando
              ? const Color(0xFFdc2626)
              : grabacion.procesando
                  ? Constantes.colorPrimarioOscuro
                  : Constantes.colorPrimario;

          final icono = grabacion.grabando
              ? Icons.mic
              : grabacion.procesando
                  ? Icons.hourglass_top
                  : Icons.mic_none;

          return GestureDetector(
            onTapDown: grabacion.grabando || grabacion.procesando
                ? null
                : (_) => context.read<GrabacionProvider>().iniciar(),
            onTapUp: grabacion.grabando
                ? (_) => onFinGrabacion()
                : null,
            onTapCancel: grabacion.grabando
                ? () => context.read<GrabacionProvider>().cancelar()
                : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorFondo,
                boxShadow: [
                  BoxShadow(
                    color: colorFondo.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(icono, size: 44, color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}

class _EntradaManual extends StatefulWidget {
  const _EntradaManual();

  @override
  State<_EntradaManual> createState() => _EntradaManualState();
}

class _EntradaManualState extends State<_EntradaManual> {
  final _controladorTexto = TextEditingController();

  @override
  void dispose() {
    _controladorTexto.dispose();
    super.dispose();
  }

  Future<void> _procesar() async {
    final grabacion = context.read<GrabacionProvider>();
    final gastos = context.read<GastosProvider>();
    await grabacion.procesarTexto(_controladorTexto.text);

    if (!mounted) return;

    if (gastos.gastoDetectado != null) {
      _controladorTexto.clear();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ConfirmarScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controladorTexto,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _procesar(),
          decoration: const InputDecoration(
            hintText: 'O escríbelo: "mercado 50 mil pesos"',
            prefixIcon: Icon(Icons.edit),
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        Consumer<GrabacionProvider>(
          builder: (context, grabacion, _) => OutlinedButton.icon(
            onPressed: grabacion.procesando ? null : _procesar,
            icon: const Icon(Icons.add),
            label: const Text('Registrar por escrito'),
          ),
        ),
      ],
    );
  }
}

class _UltimosGastos extends StatelessWidget {
  final GastosProvider provider;

  const _UltimosGastos({required this.provider});

  @override
  Widget build(BuildContext context) {
    final ultimos = provider.gastos.take(3).toList();

    if (provider.cargandoDatosIniciales) {
      return const Center(child: CircularProgressIndicator());
    }

    if (ultimos.isEmpty) {
      return const Center(
        child: Text(
          'Aún no tienes gastos registrados',
          style: TextStyle(color: Constantes.colorTextoTerciario),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Últimos gastos',
              style: TextStyle(color: Constantes.colorTextoSecundario),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Ver todos →',
                style: TextStyle(color: Constantes.colorPrimario),
              ),
            ),
          ],
        ),
        ...ultimos.map(
          (gasto) => TarjetaGasto(
            gasto: gasto,
            onTap: () => _abrirConfirmar(context, gasto.toGastoDetectado()),
            onEliminar: () => _confirmarEliminar(context, gasto.id),
          ),
        ),
      ],
    );
  }

  void _abrirConfirmar(BuildContext context, GastoDetectado gasto) {
    context.read<GastosProvider>().gastoDetectado = gasto;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ConfirmarScreen()),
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
