// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/catalogo_screen.dart
// Descripción: Lista de productos consumida desde una API REST.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ FutureBuilder para sincronizar UI con un Future
//   ✅ Los 3 estados de ConnectionState (waiting/done/error)
//   ✅ initState() para iniciar el Future UNA sola vez
//   ✅ context.push() para navegar a detalle (con historial)
//   ✅ Parámetros de ruta dinámicos (:productoId)
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/producto.dart';
import '../services/api_service.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final ApiService _api = ApiService();

  // ⚠️ IMPORTANTE: el Future se guarda en el STATE,
  // NO se crea en build(). Si se creara en build(),
  // se relanzaría la petición HTTP en cada rebuild.
  late final Future<List<Producto>> _futureProductos;

  @override
  void initState() {
    super.initState();
    // El Future se inicia UNA SOLA VEZ aquí.
    _futureProductos = _api.fetchProductos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🛍️ Catálogo — FutureBuilder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _mostrarExplicacion(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _bannerExplicacion(),
          Expanded(
            child: FutureBuilder<List<Producto>>(
              future: _futureProductos,
              // builder se llama cada vez que el estado del Future cambia.
              builder: (context, snapshot) {

                // ── Estado 1: Esperando respuesta ──────────
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF54C5F8)),
                        SizedBox(height: 16),
                        Text('⏳ Future en curso...',
                            style: TextStyle(color: Colors.white54)),
                        Text('Cargando desde JSONPlaceholder API',
                            style: TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  );
                }

                // ── Estado 2: Error ─────────────────────────
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.redAccent, size: 48),
                          const SizedBox(height: 12),
                          Text('snapshot.hasError = true',
                              style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontFamily: 'monospace', fontSize: 13)),
                          const SizedBox(height: 8),
                          Text(snapshot.error.toString(),
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 12),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => setState(() {}),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // ── Estado 3: Datos disponibles ─────────────
                final productos = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8),
                  itemCount: productos.length,
                  itemBuilder: (context, index) {
                    return _tarjetaProducto(context, productos[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerExplicacion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFF54C5F8).withOpacity(0.08),
      child: const Text(
        '📡 FutureBuilder conectado a JSONPlaceholder API\n'
        'Toca un producto → context.push(\'/catalogo/producto/:id\')',
        style: TextStyle(color: Color(0xFF54C5F8), fontSize: 11),
      ),
    );
  }

  Widget _tarjetaProducto(BuildContext context, Producto producto) {
    final categoriaColor = _colorCategoria(producto.categoria);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: categoriaColor.withOpacity(0.15),
          child: Text(producto.id.toString(),
              style: TextStyle(color: categoriaColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        title: Text(
          producto.titulo,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          maxLines: 1, overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            _chipCategoria(producto.categoria, categoriaColor),
            const Spacer(),
            Text('\$${producto.precio.toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xFF01FFCB), fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white24),
        onTap: () {
          // context.push() agrega al stack de navegación.
          // Permite volver con el botón back.
          context.push('/catalogo/producto/${producto.id}');
        },
      ),
    );
  }

  Widget _chipCategoria(String categoria, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(categoria,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }

  Color _colorCategoria(String cat) {
    return switch (cat) {
      'Electrónica' => const Color(0xFF54C5F8),
      'Ropa' => const Color(0xFFFF6B9D),
      'Libros' => Colors.amber,
      'Hogar' => const Color(0xFF01FFCB),
      _ => Colors.purple,
    };
  }

  void _mostrarExplicacion(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('FutureBuilder explicado',
            style: TextStyle(color: Color(0xFF54C5F8))),
        content: const Text(
          'FutureBuilder escucha el estado de un Future y reconstruye '
          'el widget automáticamente.\n\n'
          '⏳ waiting → CircularProgressIndicator\n'
          '❌ hasError → Mensaje de error\n'
          '✅ hasData → Lista de productos\n\n'
          'El Future se guarda en initState() para evitar '
          'peticiones repetidas en cada rebuild.',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('👍 Entendido', style: TextStyle(color: Color(0xFF54C5F8))),
          ),
        ],
      ),
    );
  }
}
