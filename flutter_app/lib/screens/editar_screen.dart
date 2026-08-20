import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';
import '../widgets/widgets_compartidos.dart';

class EditarScreen extends StatefulWidget {
  const EditarScreen({super.key});

  @override
  State<EditarScreen> createState() => _EditarScreenState();
}

class _EditarScreenState extends State<EditarScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _montoController;
  late final TextEditingController _descripcionController;
  String _categoria = '';
  String _metodoPago = '';
  String _subMetodoPago = '';
  String _fecha = '';

  late final GastosProvider _provider;
  bool _tieneGastoEditando = false;

  @override
  void initState() {
    super.initState();
    _provider = context.read<GastosProvider>();
    final gasto = _provider.gastoEditando;
    final detectado = _provider.gastoDetectado;
    _tieneGastoEditando = gasto != null;

    _montoController = TextEditingController(
      text: (gasto?.monto ?? detectado?.monto)?.toString() ?? '',
    );
    _descripcionController = TextEditingController(
      text: gasto?.descripcion ?? detectado?.descripcion ?? '',
    );
    _categoria = gasto?.categoria ??
        detectado?.categoria ??
        (_provider.categorias.isNotEmpty ? _provider.categorias.first : '');
    _metodoPago = gasto?.metodoPago ??
        detectado?.metodoPago ??
        (_provider.metodosPago.isNotEmpty ? _provider.metodosPago.first : '');
    _subMetodoPago = gasto?.subMetodoPago ?? detectado?.subMetodoPago ?? '';
    _fecha = gasto?.fecha ?? detectado?.fecha ?? Formateo.fechaHoy();
  }

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    HapticFeedback.lightImpact();
    final ahora = DateTime.now();
    final inicial = _fecha.isNotEmpty ? DateTime.parse(_fecha) : ahora;

    final seleccionada = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (seleccionada != null) {
      setState(() {
        final mes = seleccionada.month.toString().padLeft(2, '0');
        final dia = seleccionada.day.toString().padLeft(2, '0');
        _fecha = '${seleccionada.year}-$mes-$dia';
      });
    }
  }

  Future<void> _eliminar() async {
    final gasto = _provider.gastoEditando;
    if (gasto == null) return;

    final confirmar = await mostrarDialogoEliminar(context);
    if (!confirmar) return;
    if (!mounted) return;

    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final exito = await _provider.eliminarGasto(gasto.id);

    if (!mounted) return;

    if (exito) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gasto eliminado correctamente')),
      );
      navigator.popUntil((route) => route.isFirst);
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(_provider.error ?? 'Error al eliminar el gasto')),
      );
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final monto = int.tryParse(_montoController.text.trim()) ?? 0;
    if (monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El monto es inválido o no es un número positivo'),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();

    final datos = {
      'monto': monto,
      'categoria': _categoria,
      'metodo_pago': _metodoPago,
      'sub_metodo_pago': _metodoPago == 'Billetera digital' ? _subMetodoPago : '',
      'descripcion': _descripcionController.text.trim(),
      'fecha': _fecha,
    };

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final provider = context.read<GastosProvider>();
    final exito = await provider.guardarEdicion(datos);

    if (!context.mounted) return;

    final mensajeError = provider.error ?? 'Error al guardar el gasto';

    if (exito) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gasto guardado correctamente')),
      );
      navigator.popUntil((route) => route.isFirst);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(mensajeError)));
    }
  }

  Future<void> _seleccionarCategoria() async {
    HapticFeedback.lightImpact();
    final provider = context.read<GastosProvider>();
    final seleccion = await mostrarSelectorLista<String>(
      context: context,
      titulo: 'Categoría',
      items: provider.categorias,
      nombre: (c) => c,
      valorActual: _categoria,
      iconoPersonalizado: (c) => Icon(
        Constantes.iconosCategoria[c] ?? Icons.help_outline,
        size: 20,
        color: Constantes.coloresCategoria[c] ?? Constantes.colorTextoTerciario,
      ),
    );
    if (seleccion != null) setState(() => _categoria = seleccion);
  }

  Future<void> _seleccionarMetodoPago() async {
    HapticFeedback.lightImpact();
    final provider = context.read<GastosProvider>();
    final seleccion = await mostrarSelectorLista<String>(
      context: context,
      titulo: 'Método de pago',
      items: provider.metodosPago,
      nombre: (m) => m,
      valorActual: _metodoPago,
    );
    if (seleccion != null) {
      setState(() {
        _metodoPago = seleccion;
        if (seleccion != 'Billetera digital') _subMetodoPago = '';
      });
    }
  }

  Future<void> _seleccionarBilletera() async {
    HapticFeedback.lightImpact();
    final seleccion = await mostrarSelectorLista<String>(
      context: context,
      titulo: 'Billetera digital',
      items: Constantes.billeterasDigitales,
      nombre: (b) => b,
      valorActual: _subMetodoPago.isNotEmpty ? _subMetodoPago : null,
    );
    if (seleccion != null) setState(() => _subMetodoPago = seleccion);
  }

  @override
  Widget build(BuildContext context) {
    final colorCategoria =
        Constantes.coloresCategoria[_categoria] ?? Constantes.colorPrimario;
    final iconoCategoria =
        Constantes.iconosCategoria[_categoria] ?? Icons.help_outline;

    return Scaffold(
      backgroundColor: Constantes.colorFondo,
      body: Container(
        decoration: const BoxDecoration(gradient: Constantes.gradienteFondo),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
                BarraNavegacionSuperior(
                  titulo: _tieneGastoEditando ? 'Editar gasto' : 'Nuevo gasto',
                  onVolver: () => Navigator.pop(context),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Constantes.espacioL,
                    Constantes.espacioL,
                    Constantes.espacioL,
                    0,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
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
                            size: 32,
                            color: colorCategoria,
                          ),
                        ),
                        const SizedBox(height: Constantes.espacioL),
                        _CampoFormulario(
                          controlador: _montoController,
                          etiqueta: 'Monto (\$)',
                          icono: Icons.payments_rounded,
                          tipoTeclado: TextInputType.number,
                          validador: (valor) {
                            final numero = int.tryParse((valor ?? '').trim());
                            if (numero == null || numero <= 0) {
                              return 'Ingresa un monto válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: Constantes.espacioM),
                        _CampoSelector(
                          etiqueta: 'Categoría',
                          icono: iconoCategoria,
                          colorIcono: colorCategoria,
                          valor: _categoria,
                          onTap: _seleccionarCategoria,
                        ),
                        const SizedBox(height: Constantes.espacioM),
                        _CampoSelector(
                          etiqueta: 'Método de pago',
                          icono: Icons.credit_card_rounded,
                          colorIcono: Constantes.colorPrimario,
                          valor: _metodoPago,
                          onTap: _seleccionarMetodoPago,
                        ),
                        if (_metodoPago == 'Billetera digital') ...[
                          const SizedBox(height: Constantes.espacioM),
                          _CampoSelector(
                            etiqueta: 'Billetera digital',
                            icono: Icons.account_balance_wallet_rounded,
                            colorIcono: Constantes.colorPrimario,
                            valor: _subMetodoPago.isNotEmpty
                                ? _subMetodoPago
                                : 'Seleccionar',
                            onTap: _seleccionarBilletera,
                          ),
                        ],
                        const SizedBox(height: Constantes.espacioM),
                        _CampoFormulario(
                          controlador: _descripcionController,
                          etiqueta: 'Descripción',
                          icono: Icons.notes_rounded,
                          maxLength: 200,
                          validador: (valor) {
                            if ((valor ?? '').trim().isEmpty) {
                              return 'La descripción es requerida';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: Constantes.espacioM),
                        GestureDetector(
                          onTap: _seleccionarFecha,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Constantes.espacioM,
                              vertical: Constantes.espacioM,
                            ),
                            decoration: BoxDecoration(
                              color: Constantes.colorFondoSuperior,
                              borderRadius:
                                  BorderRadius.circular(Constantes.radioM),
                              border: Border.all(
                                color: Constantes.colorBorde,
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 20,
                                  color: Constantes.colorPrimario
                                      .withValues(alpha: 0.7),
                                ),
                                const SizedBox(width: Constantes.espacioS + 4),
                                Text(
                                  Formateo.fecha(_fecha),
                                  style: GoogleFonts.dmSans(
                                    fontSize: Constantes.tamanoBody,
                                    color: Constantes.colorTextoPrimario,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: Constantes.colorTextoTerciario,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: Constantes.espacioXL),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: Constantes.espacioS + 4),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _guardar,
                                child: const Text('Guardar'),
                              ),
                            ),
                          ],
                        ),
                        if (_tieneGastoEditando) ...[
                          const SizedBox(height: Constantes.espacioM),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed: _eliminar,
                              icon: const Icon(Icons.delete_outline_rounded, color: Constantes.colorError),
                              label: Text(
                                'Eliminar gasto',
                                style: GoogleFonts.dmSans(
                                  color: Constantes.colorError,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: Constantes.espacioM),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: Constantes.espacioXXL),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampoFormulario extends StatelessWidget {
  final TextEditingController controlador;
  final String etiqueta;
  final IconData icono;
  final TextInputType? tipoTeclado;
  final int? maxLength;
  final String? Function(String?)? validador;

  const _CampoFormulario({
    required this.controlador,
    required this.etiqueta,
    required this.icono,
    this.tipoTeclado,
    this.maxLength,
    this.validador,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      keyboardType: tipoTeclado,
      maxLength: maxLength,
      validator: validador,
      style: GoogleFonts.dmSans(
        fontSize: Constantes.tamanoBody,
        color: Constantes.colorTextoPrimario,
      ),
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixIcon: Icon(
          icono,
          size: 20,
          color: Constantes.colorPrimario.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _CampoSelector extends StatelessWidget {
  final String etiqueta;
  final IconData icono;
  final Color colorIcono;
  final String valor;
  final VoidCallback onTap;

  const _CampoSelector({
    required this.etiqueta,
    required this.icono,
    required this.colorIcono,
    required this.valor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Constantes.espacioM,
          vertical: Constantes.espacioM,
        ),
        decoration: BoxDecoration(
          color: Constantes.colorFondoSuperior,
          borderRadius: BorderRadius.circular(Constantes.radioM),
          border: Border.all(color: Constantes.colorBorde, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(
              icono,
              size: 20,
              color: colorIcono.withValues(alpha: 0.7),
            ),
            const SizedBox(width: Constantes.espacioS + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiqueta,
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
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Constantes.colorTextoTerciario,
            ),
          ],
        ),
      ),
    );
  }
}
