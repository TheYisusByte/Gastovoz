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
import 'flujo_voz_screen.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  bool _mostrarCampoTexto = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Encabezado(),
              const SizedBox(height: 28),
              const _ResumenRapido(),
              const SizedBox(height: 32),
              _BotonGrabar(
                onGrabar: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FlujoVozScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
              _BotonesAlternar(
                mostrarCampo: _mostrarCampoTexto,
                onToggle: () => setState(() => _mostrarCampoTexto = !_mostrarCampoTexto),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: _mostrarCampoTexto
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: _EntradaManual(
                          onEnviado: () => setState(() => _mostrarCampoTexto = false),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 32),
              Consumer<GastosProvider>(
                builder: (context, provider, _) => _UltimosGastos(provider: provider),
              ),
              const SizedBox(height: 24),
            ],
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
              style: const TextStyle(
                fontSize: 14,
                color: Constantes.colorTextoTerciario,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'GastoVoz',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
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
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Constantes.colorBorde, width: 0.5),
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
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: Constantes.gradientePrimario,
            borderRadius: BorderRadius.circular(24),
            boxShadow: Constantes.sombraPrimaria,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total del mes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0x990F0E0C),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0x200F0E0C),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$cantidad gastos',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xCC0F0E0C),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  Formateo.moneda(total),
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F0E0C),
                    letterSpacing: -1.5,
                    height: 1.0,
                  ),
                ),
              ),
              if (categoria != 'N/A') ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Más gastaste en $categoria',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0x800F0E0C),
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

class _BotonGrabar extends StatelessWidget {
  final VoidCallback onGrabar;

  const _BotonGrabar({required this.onGrabar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onGrabar,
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
            margin: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: Constantes.gradientePrimario,
            ),
            child: const Icon(
              Icons.mic_none_rounded,
              size: 32,
              color: Color(0xFF0F0E0C),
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: mostrarCampo
                ? Constantes.colorPrimario.withValues(alpha: 0.1)
                : Constantes.colorTarjeta,
            borderRadius: BorderRadius.circular(100),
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
                mostrarCampo ? Icons.keyboard_hide_rounded : Icons.keyboard_rounded,
                size: 16,
                color: mostrarCampo
                    ? Constantes.colorPrimario
                    : Constantes.colorTextoTerciario,
              ),
              const SizedBox(width: 8),
              Text(
                mostrarCampo ? 'Cerrar' : 'Escribir',
                style: TextStyle(
                  fontSize: 13,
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

class _EntradaManual extends StatefulWidget {
  final VoidCallback? onEnviado;

  const _EntradaManual({this.onEnviado});

  @override
  State<_EntradaManual> createState() => _EntradaManualState();
}

class _EntradaManualState extends State<_EntradaManual> {
  final _controladorTexto = TextEditingController();
  final _focusNode = FocusNode();
  bool _tieneTexto = false;

  @override
  void initState() {
    super.initState();
    _controladorTexto.addListener(() {
      final nuevo = _controladorTexto.text.trim().isNotEmpty;
      if (nuevo != _tieneTexto) {
        setState(() => _tieneTexto = nuevo);
      }
    });
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controladorTexto.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _procesar() async {
    if (_controladorTexto.text.trim().isEmpty) return;

    final grabacion = context.read<GrabacionProvider>();
    final gastos = context.read<GastosProvider>();
    await grabacion.procesarTexto(_controladorTexto.text);

    if (!mounted) return;

    if (gastos.gastoDetectado != null) {
      _controladorTexto.clear();
      widget.onEnviado?.call();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ConfirmarScreen()),
      );
    }
  }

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
              controller: _controladorTexto,
              focusNode: _focusNode,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _procesar(),
              style: const TextStyle(
                fontSize: 15,
                color: Constantes.colorTextoPrimario,
              ),
              decoration: const InputDecoration(
                hintText: 'Ej: "mercado 50 mil pesos"',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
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
              onTap: _procesar,
              child: Icon(
                Icons.arrow_upward_rounded,
                size: 18,
                color: _tieneTexto ? const Color(0xFF0F0E0C) : Constantes.colorTextoTerciario,
              ),
            ),
          ),
        ],
      ),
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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(
            color: Constantes.colorPrimario,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (ultimos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Constantes.colorTarjeta,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Constantes.colorBorde, width: 0.5),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Constantes.colorPrimario.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 28,
                color: Constantes.colorPrimario.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sin gastos aún',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Constantes.colorTextoSecundario,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Toca el micrófono para registrar tu primer gasto',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Constantes.colorTextoTerciario,
              ),
            ),
          ],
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
              'Recientes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Constantes.colorTextoPrimario,
                letterSpacing: -0.3,
              ),
            ),
            TextButton(
              onPressed: () {
                final state = context.findAncestorStateOfType<State>();
                if (state != null && state is _InicioScreenState) {
                  // Navigate to historial tab
                }
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: Size.zero,
              ),
              child: const Text(
                'Ver todo',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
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
