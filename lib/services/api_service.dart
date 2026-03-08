// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: services/api_service.dart
// Descripción: Servicio de consumo de API REST pública.
//              Usa JSONPlaceholder (https://jsonplaceholder.typicode.com)
//              como API de demo gratuita y sin autenticación.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ Future<T> como tipo de retorno de operaciones async
//   ✅ async/await para operaciones de red
//   ✅ try/catch para manejo de errores asíncronos
//   ✅ Deserialización de JSON a objetos Dart
//   ✅ Future.delayed para simular latencias adicionales
//   ✅ Future.wait para ejecutar múltiples Futures en paralelo
// =============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/producto.dart';
import '../models/comentario.dart';

class ApiService {
  // URL base de la API pública de demo
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // ──────────────────────────────────────────────────
  // 1. Future básico: obtener lista de productos
  //    (jsonplaceholder llama "posts" a los recursos,
  //     los mapeamos como "Producto" para el contexto)
  // ──────────────────────────────────────────────────
  Future<List<Producto>> fetchProductos() async {
    // await suspende la ejecución hasta que la respuesta llegue.
    // El event loop de Dart sigue procesando otros eventos.
    final response = await http.get(
      Uri.parse('$_baseUrl/posts?_limit=20'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      // Mapear JSON a lista de objetos Producto
      return json.map((e) => Producto.fromJson(e)).toList();
    } else {
      // Lanzar excepción para que el caller la maneje con try/catch
      throw Exception('Error al cargar productos: ${response.statusCode}');
    }
  }

  // ──────────────────────────────────────────────────
  // 2. Future con parámetro: detalle de un producto
  // ──────────────────────────────────────────────────
  Future<Producto> fetchProductoDetalle(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/posts/$id'));

    if (response.statusCode == 200) {
      return Producto.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Producto $id no encontrado');
    }
  }

  // ──────────────────────────────────────────────────
  // 3. Otro Future: comentarios de un producto
  // ──────────────────────────────────────────────────
  Future<List<Comentario>> fetchComentarios(int productoId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/posts/$productoId/comments'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => Comentario.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar comentarios');
    }
  }

  // ──────────────────────────────────────────────────
  // 4. Future.wait: cargar detalle + comentarios EN PARALELO
  //    Mucho más eficiente que awaitar uno tras otro.
  //    Tiempo total ≈ max(t1, t2) en lugar de t1 + t2
  // ──────────────────────────────────────────────────
  Future<Map<String, dynamic>> fetchDetalleCompleto(int id) async {
    // Ambos Futures inician al mismo tiempo ⚡
    final results = await Future.wait([
      fetchProductoDetalle(id),
      fetchComentarios(id),
    ]);

    return {
      'producto': results[0] as Producto,
      'comentarios': results[1] as List<Comentario>,
    };
  }

  // ──────────────────────────────────────────────────
  // 5. Futures para la pantalla de demo educativa
  //    Incluye delays intencionales para visualizar estados
  // ──────────────────────────────────────────────────

  // Simula una operación exitosa con delay visible
  Future<String> futureExitoso({int segundos = 2}) async {
    await Future.delayed(Duration(seconds: segundos));
    return '✅ Datos recibidos exitosamente después de ${segundos}s';
  }

  // Simula una operación que FALLA
  Future<String> futureConError() async {
    await Future.delayed(const Duration(seconds: 2));
    throw Exception('💥 Error simulado: el servidor no respondió');
  }

  // Simula múltiples operaciones en paralelo
  Future<List<String>> futuresEnParalelo() async {
    final results = await Future.wait([
      Future.delayed(const Duration(seconds: 1), () => '📦 Inventario cargado (1s)'),
      Future.delayed(const Duration(seconds: 2), () => '👤 Usuario cargado (2s)'),
      Future.delayed(const Duration(seconds: 3), () => '💰 Precios cargados (3s)'),
    ]);
    return results;
  }
}
