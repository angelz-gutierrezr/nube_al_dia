import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/servicio.dart';

/// Operaciones CRUD sobre la colección "servicios" de Cloud Firestore.
class ServiciosRepo {
  ServiciosRepo._();

  static final CollectionReference<Map<String, dynamic>> _coleccion =
      FirebaseFirestore.instance.collection('servicios');

  /// Recuperación: lista en tiempo real, ordenada por nombre.
  static Stream<List<Servicio>> listar() {
    return _coleccion.orderBy('nombre').snapshots().map(
          (snapshot) => snapshot.docs.map(Servicio.fromDoc).toList(),
        );
  }

  /// Recuperación: un solo servicio en tiempo real.
  static Stream<Servicio?> obtener(String id) {
    return _coleccion.doc(id).snapshots().map(
          (doc) => doc.exists ? Servicio.fromDoc(doc) : null,
        );
  }

  /// Agregar.
  static Future<void> agregar(Servicio servicio) async {
    await _coleccion.add(<String, dynamic>{
      ...servicio.toMap(),
      'creado': FieldValue.serverTimestamp(),
    });
  }

  /// Actualización.
  static Future<void> actualizar(Servicio servicio) async {
    await _coleccion.doc(servicio.id).update(<String, dynamic>{
      ...servicio.toMap(),
      'actualizado': FieldValue.serverTimestamp(),
    });
  }

  /// Borrado.
  static Future<void> borrar(String id) async {
    await _coleccion.doc(id).delete();
  }
}
