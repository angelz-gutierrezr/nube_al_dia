import 'package:material_ui/material_ui.dart';

import '../models/servicio.dart';
import '../services/servicios_repo.dart';
import 'home_screen.dart';
import 'servicio_form_screen.dart';

class ServicioDetalleScreen extends StatelessWidget {
  const ServicioDetalleScreen({super.key, required this.servicioId});

  final String servicioId;

  Future<void> _borrar(BuildContext context, Servicio servicio) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Borrar servicio'),
        content: Text('¿Seguro que quieres borrar "${servicio.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmar != true) {
      return;
    }
    await ServiciosRepo.borrar(servicioId);
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Servicio?>(
      stream: ServiciosRepo.obtener(servicioId),
      builder: (context, snapshot) {
        final servicio = snapshot.data;
        if (servicio == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle del servicio')),
            body: Center(
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const CircularProgressIndicator()
                  : const Text('El servicio ya no existe.'),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(servicio.nombre),
            actions: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ServicioFormScreen(servicio: servicio),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Borrar',
                icon: const Icon(Icons.delete),
                onPressed: () => _borrar(context, servicio),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 10,
                    backgroundColor: servicio.color,
                  ),
                  title: Text(
                    servicio.estado,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(servicio.ambiente),
                ),
              ),
              Card(
                child: ListTile(
                  title: const Text('Proyecto'),
                  subtitle: Text(servicio.proyecto),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Gasto del mes'),
                      Text(
                        '\$ ${servicio.gastoActual.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BarraGasto(
                        gasto: servicio.gastoActual,
                        presupuesto: servicio.presupuestoMensual,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Presupuesto: '
                        '\$ ${servicio.presupuestoMensual.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
