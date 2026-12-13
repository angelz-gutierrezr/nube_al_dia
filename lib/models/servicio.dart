import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Un servicio en la nube que la app vigila.
class Servicio {
  const Servicio({
    this.id,
    required this.nombre,
    required this.ambiente,
    required this.proyecto,
    required this.estado,
    required this.presupuestoMensual,
    required this.gastoActual,
  });

  static const List<String> ambientes = ['Producción', 'Pruebas'];
  static const List<String> estados = ['En línea', 'Con aviso', 'Con falla'];

  final String? id;
  final String nombre;
  final String ambiente;
  final String proyecto;
  final String estado;
  final double presupuestoMensual;
  final double gastoActual;

  factory Servicio.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Servicio(
      id: doc.id,
      nombre: (data['nombre'] ?? '') as String,
      ambiente: (data['ambiente'] ?? ambientes.first) as String,
      proyecto: (data['proyecto'] ?? '') as String,
      estado: (data['estado'] ?? estados.first) as String,
      presupuestoMensual: ((data['presupuestoMensual'] ?? 0) as num).toDouble(),
      gastoActual: ((data['gastoActual'] ?? 0) as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'nombre': nombre,
      'ambiente': ambiente,
      'proyecto': proyecto,
      'estado': estado,
      'presupuestoMensual': presupuestoMensual,
      'gastoActual': gastoActual,
    };
  }

  /// Color de semáforo según el estado.
  Color get color {
    switch (estado) {
      case 'Con falla':
        return const Color(0xFFD64545);
      case 'Con aviso':
        return const Color(0xFFE0A100);
      default:
        return const Color(0xFF2E9E5B);
    }
  }
}
