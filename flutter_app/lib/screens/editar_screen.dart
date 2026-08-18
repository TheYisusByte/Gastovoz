import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/constantes.dart';
import '../providers/gastos_provider.dart';
import '../services/formateo.dart';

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

  @override
  void initState() {
    super.initState();
    final provider = context.read<GastosProvider>();
    final gasto = provider.gastoEditando;
    final detectado = provider.gastoDetectado;

    _montoController = TextEditingController(
      text: (gasto?.monto ?? detectado?.monto)?.toString() ?? '',
    );
    _descripcionController = TextEditingController(
      text: gasto?.descripcion ?? detectado?.descripcion ?? '',
    );
    _categoria = gasto?.categoria ??
        detectado?.categoria ??
        (provider.categorias.isNotEmpty ? provider.categorias.first : '');
    _metodoPago = gasto?.metodoPago ??
        detectado?.metodoPago ??
        (provider.metodosPago.isNotEmpty ? provider.metodosPago.first : '');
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

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final monto = int.tryParse(_montoController.text.trim()) ?? 0;
    if (monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El monto es inválido o no es un número positivo')),
      );
      return;
    }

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
      messenger.showSnackBar(
        SnackBar(content: Text(mensajeError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Constantes.colorTarjeta,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Constantes.colorBorde, width: 0.5),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: Constantes.colorTextoSecundario,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Editar gasto',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Constantes.colorTextoPrimario,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 36),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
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
                        const SizedBox(height: 24),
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
                        const SizedBox(height: 16),
                        _CampoSelector(
                          etiqueta: 'Categoría',
                          icono: iconoCategoria,
                          colorIcono: colorCategoria,
                          valor: _categoria,
                          opciones: provider.categorias,
                          onSeleccionado: (valor) => setState(() => _categoria = valor),
                        ),
                        const SizedBox(height: 16),
                        _CampoSelector(
                          etiqueta: 'Método de pago',
                          icono: Icons.credit_card_rounded,
                          colorIcono: Constantes.colorPrimario,
                          valor: _metodoPago,
                          opciones: provider.metodosPago,
                          onSeleccionado: (valor) => setState(() {
                            _metodoPago = valor;
                            if (valor != 'Billetera digital') {
                              _subMetodoPago = '';
                            }
                          }),
                        ),
                        if (_metodoPago == 'Billetera digital') ...[
                          const SizedBox(height: 16),
                          _CampoSelector(
                            etiqueta: 'Billetera digital',
                            icono: Icons.account_balance_wallet_rounded,
                            colorIcono: Constantes.colorPrimario,
                            valor: _subMetodoPago.isNotEmpty ? _subMetodoPago : 'Seleccionar',
                            opciones: Constantes.billeterasDigitales,
                            onSeleccionado: (valor) => setState(() => _subMetodoPago = valor),
                          ),
                        ],
                        const SizedBox(height: 16),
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
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _seleccionarFecha,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: Constantes.colorFondoSuperior,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Constantes.colorBorde, width: 0.5),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 20,
                                  color: Constantes.colorPrimario.withValues(alpha: 0.7),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  Formateo.fecha(_fecha),
                                  style: const TextStyle(
                                    fontSize: 15,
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
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _guardar,
                                child: const Text('Guardar'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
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
      style: const TextStyle(
        fontSize: 15,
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
  final List<String> opciones;
  final ValueChanged<String> onSeleccionado;

  const _CampoSelector({
    required this.etiqueta,
    required this.icono,
    required this.colorIcono,
    required this.valor,
    required this.opciones,
    required this.onSeleccionado,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _mostrarSelector(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Constantes.colorFondoSuperior,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Constantes.colorBorde, width: 0.5),
        ),
        child: Row(
          children: [
            Icon(
              icono,
              size: 20,
              color: colorIcono.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiqueta,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Constantes.colorTextoTerciario,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    valor,
                    style: const TextStyle(
                      fontSize: 15,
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

  void _mostrarSelector(BuildContext context) {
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
            Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Constantes.colorTextoPrimario,
              ),
            ),
            const SizedBox(height: 16),
            ...opciones.map((opcion) => ListTile(
                  title: Text(
                    opcion,
                    style: const TextStyle(color: Constantes.colorTextoPrimario),
                  ),
                  trailing: valor == opcion
                      ? const Icon(Icons.check_rounded, color: Constantes.colorPrimario)
                      : null,
                  onTap: () {
                    onSeleccionado(opcion);
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
