// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: models/comentario.dart
// =============================================================

class Comentario {
  final int id;
  final int postId;
  final String nombre;
  final String email;
  final String cuerpo;

  const Comentario({
    required this.id,
    required this.postId,
    required this.nombre,
    required this.email,
    required this.cuerpo,
  });

  factory Comentario.fromJson(Map<String, dynamic> json) {
    return Comentario(
      id: json['id'] as int,
      postId: json['postId'] as int,
      nombre: json['name'] as String,
      email: json['email'] as String,
      cuerpo: json['body'] as String,
    );
  }
}
