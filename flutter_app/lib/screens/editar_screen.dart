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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Gasto'),
        centerTitle: true,
        backgroundColor: Constantes.colorFondo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _montoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto (\$)',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final numero = int.tryParse((valor ?? '').trim());
                  if (numero == null || numero <= 0) {
                    return 'Ingresa un monto válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: provider.categorias
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (valor) => setState(() => _categoria = valor ?? _categoria),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _metodoPago,
                decoration: const InputDecoration(
                  labelText: 'Método de pago',
                  border: OutlineInputBorder(),
                ),
                items: provider.metodosPago
                    .map((met) => DropdownMenuItem(value: met, child: Text(met)))
                    .toList(),
                onChanged: (valor) => setState(() => _metodoPago = valor ?? _metodoPago),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if ((valor ?? '').trim().isEmpty) {
                    return 'La descripción es requerida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _seleccionarFecha,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 8),
                      Text(Formateo.fecha(_fecha)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _guardar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Constantes.colorPrimario,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Guardar',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Constantes.colorPrimario),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
