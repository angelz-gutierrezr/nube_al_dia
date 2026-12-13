import 'package:material_ui/material_ui.dart';

import '../models/servicio.dart';
import '../services/servicios_repo.dart';

/// Formulario para agregar un servicio o actualizar uno existente.
class ServicioFormScreen extends StatefulWidget {
  const ServicioFormScreen({super.key, this.servicio});

  final Servicio? servicio;

  @override
  State<ServicioFormScreen> createState() => _ServicioFormScreenState();
}

class _ServicioFormScreenState extends State<ServicioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _proyecto;
  late final TextEditingController _presupuesto;
  late final TextEditingController _gasto;
  late String _ambiente;
  late String _estado;
  bool _guardando = false;

  bool get _esEdicion => widget.servicio != null;

  @override
  void initState() {
    super.initState();
    final servicio = widget.servicio;
    _nombre = TextEditingController(text: servicio?.nombre ?? '');
    _proyecto = TextEditingController(text: servicio?.proyecto ?? '');
    _presupuesto = TextEditingController(
      text: servicio == null ? '' : servicio.presupuestoMensual.toString(),
    );
    _gasto = TextEditingController(
      text: servicio == null ? '' : servicio.gastoActual.toString(),
    );
    _ambiente = servicio?.ambiente ?? Servicio.ambientes.first;
    _estado = servicio?.estado ?? Servicio.estados.first;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _proyecto.dispose();
    _presupuesto.dispose();
    _gasto.dispose();
    super.dispose();
  }

  String? _validarTexto(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) {
      return 'Este dato es obligatorio';
    }
    if (texto.length > 60) {
      return 'Máximo 60 caracteres';
    }
    return null;
  }

  String? _validarMonto(String? valor) {
    final monto = double.tryParse((valor ?? '').trim());
    if (monto == null || monto < 0) {
      return 'Escribe una cantidad válida';
    }
    return null;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _guardando = true);
    final servicio = Servicio(
      id: widget.servicio?.id,
      nombre: _nombre.text.trim(),
      ambiente: _ambiente,
      proyecto: _proyecto.text.trim(),
      estado: _estado,
      presupuestoMensual: double.parse(_presupuesto.text.trim()),
      gastoActual: double.parse(_gasto.text.trim()),
    );
    try {
      if (_esEdicion) {
        await ServiciosRepo.actualizar(servicio);
      } else {
        await ServiciosRepo.agregar(servicio);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar servicio' : 'Agregar servicio'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(
                labelText: 'Nombre del servicio',
                border: OutlineInputBorder(),
              ),
              validator: _validarTexto,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _proyecto,
              decoration: const InputDecoration(
                labelText: 'Proyecto',
                border: OutlineInputBorder(),
              ),
              validator: _validarTexto,
            ),
            const SizedBox(height: 16),
            const Text('Ambiente'),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: [
                for (final ambiente in Servicio.ambientes)
                  ButtonSegment<String>(value: ambiente, label: Text(ambiente)),
              ],
              selected: <String>{_ambiente},
              onSelectionChanged: (seleccion) {
                setState(() => _ambiente = seleccion.first);
              },
            ),
            const SizedBox(height: 16),
            const Text('Estado'),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: [
                for (final estado in Servicio.estados)
                  ButtonSegment<String>(value: estado, label: Text(estado)),
              ],
              selected: <String>{_estado},
              onSelectionChanged: (seleccion) {
                setState(() => _estado = seleccion.first);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _presupuesto,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Presupuesto mensual',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              validator: _validarMonto,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _gasto,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Gasto actual del mes',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              validator: _validarMonto,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(_guardando ? 'Guardando...' : 'Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
