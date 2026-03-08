// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/producto_detalle_screen.dart
// Descripción: Detalle de producto con carga paralela
//              de datos y comentarios via Future.wait().
//              También es el destino de los DEEP LINKS.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ Future.wait(): carga paralela de múltiples Futures
//   ✅ Parámetros de ruta: productoId extraído desde la URL
//   ✅ Parámetros de query: ?origen=deeplink
//   ✅ Deep Link: esta pantalla es accesible via URL externa
//   ✅ context.pop() para regresar con valor opcional
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/producto.dart';
import '../models/comentario.dart';
import '../services/api_service.dart';

class ProductoDetalleScreen extends StatefulWidget {
  final int productoId;
  final String origen; // 'app' o 'deeplink'

  const ProductoDetalleScreen({
    super.key,
    required this.productoId,
    required this.origen,
  });

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  final ApiService _api = ApiService();
  late final Future<Map<String, dynamic>> _futureCompleto;

  @override
  void initState() {
    super.initState();
    // Future.wait carga producto + comentarios EN PARALELO
    // Tiempo total ≈ max(t_producto, t_comentarios)
    // en lugar de t_producto + t_comentarios (secuencial)
    _futureCompleto = _api.fetchDetalleCompleto(widget.productoId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Producto #${widget.productoId}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // context.pop() regresa a la pantalla anterior
            // Si viene de deep link externo, canPop() puede ser false
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/catalogo');
            }
          },
        ),
        actions: [
          // Badge visual cuando llega por deep link
          if (widget.origen == 'deeplink')
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.link, color: Colors.amber, size: 14),
                  SizedBox(width: 4),
                  Text('Deep Link', style: TextStyle(color: Colors.amber, fontSize: 11)),
                ],
              ),
            ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureCompleto,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF54C5F8)),
                  SizedBox(height: 16),
                  Text('⚡ Future.wait() en curso...',
                      style: TextStyle(color: Colors.white54)),
                  Text('Cargando producto + comentarios en paralelo',
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return _errorView(snapshot.error.toString());
          }

          final producto = snapshot.data!['producto'] as Producto;
          final comentarios = snapshot.data!['comentarios'] as List<Comentario>;
          return _contenido(producto, comentarios);
        },
      ),
    );
  }

  Widget _contenido(Producto producto, List<Comentario> comentarios) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Banner Future.wait explicado ──────────
          _bannerFutureWait(),
          const SizedBox(height: 16),

          // ── Info del producto ──────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF54C5F8).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(producto.categoria,
                          style: const TextStyle(
                              color: Color(0xFF54C5F8), fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    const Spacer(),
                    Text('\$${producto.precio.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Color(0xFF01FFCB), fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(producto.titulo,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(producto.descripcion,
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Comentarios cargados en paralelo ──────
          Row(
            children: [
              const Text('Comentarios', style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B9D).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${comentarios.length}',
                    style: const TextStyle(
                        color: Color(0xFFFF6B9D), fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...comentarios.map((c) => _tarjetaComentario(c)),

          const SizedBox(height: 24),
          // Demo de pop con valor de retorno
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Agregar al carrito (demo pop con valor)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF01FFCB),
                side: const BorderSide(color: Color(0xFF01FFCB)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                // context.pop(valor) devuelve un valor a la pantalla anterior
                // La pantalla anterior puede awaitar este resultado con:
                // final result = await context.push('/catalogo/producto/$id');
                if (context.canPop()) {
                  context.pop('Producto #${producto.id} agregado ✅');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerFutureWait() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF01FFCB).withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF01FFCB).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚡ Future.wait() — Carga paralela',
              style: TextStyle(color: Color(0xFF01FFCB), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            'await Future.wait([\n'
            '  fetchProductoDetalle(${widget.productoId}),  // Future 1\n'
            '  fetchComentarios(${widget.productoId}),      // Future 2\n'
            ']);',
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white60),
          ),
          if (widget.origen == 'deeplink') ...[
            const SizedBox(height: 8),
            const Text('🔗 Llegaste aquí por Deep Link (parámetro ?origen=deeplink)',
                style: TextStyle(color: Colors.amber, fontSize: 11)),
          ],
        ],
      ),
    );
  }

  Widget _tarjetaComentario(Comentario c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: Color(0xFF54C5F8)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(c.nombre,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF54C5F8)),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(c.cuerpo,
              style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
        ],
      ),
    );
  }

  Widget _errorView(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 12),
            Text(error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/catalogo'),
              child: const Text('← Volver al catálogo'),
            ),
          ],
        ),
      ),
    );
  }
}
