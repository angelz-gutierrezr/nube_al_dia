import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/servicio.dart';
import '../services/servicios_repo.dart';
import 'servicio_detalle_screen.dart';
import 'servicio_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pestana = 0;
  String _ambiente = Servicio.ambientes.first;

  Future<void> _cerrarSesion() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pestana == 0 ? 'Estado' : 'Costos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: StreamBuilder<List<Servicio>>(
        stream: ServiciosRepo.listar(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('No se pudieron cargar los servicios.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final todos = snapshot.data!;
          final servicios =
              todos.where((s) => s.ambiente == _ambiente).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SegmentedButton<String>(
                  segments: [
                    for (final ambiente in Servicio.ambientes)
                      ButtonSegment<String>(
                        value: ambiente,
                        label: Text(ambiente),
                      ),
                  ],
                  selected: <String>{_ambiente},
                  onSelectionChanged: (seleccion) {
                    setState(() => _ambiente = seleccion.first);
                  },
                ),
              ),
              Expanded(
                child: _pestana == 0
                    ? _VistaEstado(servicios: servicios)
                    : _VistaCostos(servicios: servicios),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _pestana == 0
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Agregar'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ServicioFormScreen(),
                  ),
                );
              },
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (indice) => setState(() => _pestana = indice),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            label: 'Estado',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            label: 'Costos',
          ),
        ],
      ),
    );
  }
}

class _VistaEstado extends StatelessWidget {
  const _VistaEstado({required this.servicios});

  final List<Servicio> servicios;

  int _contar(String estado) {
    return servicios.where((s) => s.estado == estado).length;
  }

  @override
  Widget build(BuildContext context) {
    if (servicios.isEmpty) {
      return const Center(
        child: Text('No hay servicios registrados en este ambiente.'),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Row(
          children: [
            for (final estado in Servicio.estados)
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        Text(
                          '${_contar(estado)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(estado, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final servicio in servicios)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 8,
                backgroundColor: servicio.color,
              ),
              title: Text(servicio.nombre),
              subtitle: Text('${servicio.estado} · ${servicio.proyecto}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ServicioDetalleScreen(servicioId: servicio.id!),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _VistaCostos extends StatelessWidget {
  const _VistaCostos({required this.servicios});

  final List<Servicio> servicios;

  @override
  Widget build(BuildContext context) {
    if (servicios.isEmpty) {
      return const Center(
        child: Text('No hay servicios registrados en este ambiente.'),
      );
    }
    final gasto = servicios.fold<double>(0, (suma, s) => suma + s.gastoActual);
    final presupuesto =
        servicios.fold<double>(0, (suma, s) => suma + s.presupuestoMensual);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gasto acumulado del mes'),
                Text(
                  '\$ ${gasto.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                BarraGasto(gasto: gasto, presupuesto: presupuesto),
                const SizedBox(height: 4),
                Text('Presupuesto: \$ ${presupuesto.toStringAsFixed(2)}'),
              ],
            ),
          ),
        ),
        for (final servicio in servicios)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          servicio.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text('\$ ${servicio.gastoActual.toStringAsFixed(2)}'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  BarraGasto(
                    gasto: servicio.gastoActual,
                    presupuesto: servicio.presupuestoMensual,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Barra de avance del gasto contra el presupuesto.
class BarraGasto extends StatelessWidget {
  const BarraGasto({super.key, required this.gasto, required this.presupuesto});

  final double gasto;
  final double presupuesto;

  @override
  Widget build(BuildContext context) {
    final avance = presupuesto <= 0 ? 0.0 : gasto / presupuesto;
    Color color = const Color(0xFF156082);
    if (avance >= 0.9) {
      color = const Color(0xFFD64545);
    } else if (avance >= 0.75) {
      color = const Color(0xFFE0A100);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: avance > 1 ? 1.0 : avance,
        minHeight: 10,
        color: color,
        backgroundColor: const Color(0xFFE3E9EF),
      ),
    );
  }
}
