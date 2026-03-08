// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: models/producto.dart
// Descripción: Modelo de datos para Producto.
//
// CONCEPTO DEMOSTRADO:
//   ✅ Clase Dart con factory constructor para deserializar JSON
//   ✅ Tipos de datos fuertemente tipados (tipo seguro)
// =============================================================

class Producto {
  final int id;
  final int userId;
  final String titulo;
  final String descripcion;

  const Producto({
    required this.id,
    required this.userId,
    required this.titulo,
    required this.descripcion,
  });

  // Factory constructor: convierte un Map<String, dynamic>
  // proveniente de jsonDecode() en un objeto Producto.
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as int,
      userId: json['userId'] as int,
      titulo: json['title'] as String,
      descripcion: json['body'] as String,
    );
  }

  // Categoria simulada según el id (para hacer la UI más rica)
  String get categoria {
    final categorias = ['Electrónica', 'Ropa', 'Libros', 'Hogar', 'Deportes'];
    return categorias[id % categorias.length];
  }

  // Precio simulado basado en el id
  double get precio => 9.99 + (id * 3.50) % 90;
}
