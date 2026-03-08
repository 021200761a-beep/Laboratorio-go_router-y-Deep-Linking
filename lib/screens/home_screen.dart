// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/home_screen.dart
// Descripción: Pantalla de inicio. Sirve como dashboard
//              con accesos directos y explicaciones visuales
//              del stack de navegación actual.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ context.push() vs context.go() en práctica
//   ✅ Visualización del stack de navegación
//   ✅ Named routes con context.goNamed()
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏠 Inicio — Nav 2.0'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _mostrarInfoStack(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _seccionBienvenida(context),
            const SizedBox(height: 24),
            _seccionConceptos(context),
            const SizedBox(height: 24),
            _seccionDemoNavegacion(context),
          ],
        ),
      ),
    );
  }

  Widget _seccionBienvenida(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF54C5F8), Color(0xFF01FFCB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SIS048 · Lab 1.4', style: TextStyle(color: Colors.black54, fontSize: 12)),
          SizedBox(height: 4),
          Text('Navigation 2.0\n+ Futures', style: TextStyle(
            color: Colors.black87, fontSize: 26,
            fontWeight: FontWeight.bold, height: 1.2,
          )),
          SizedBox(height: 8),
          Text('App de demostración pedagógica.\nExplora cada sección para ver los conceptos en acción.',
            style: TextStyle(color: Colors.black54, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _seccionConceptos(BuildContext context) {
    final conceptos = [
      _ConceptoItem('🗺️', 'Router API', 'Navigation 2.0 declarativa'),
      _ConceptoItem('📦', 'go_router', 'Configurado en app_router.dart'),
      _ConceptoItem('🔗', 'Deep Link', '/catalogo/producto/:id'),
      _ConceptoItem('⚡', 'Futures', 'async/await + FutureBuilder'),
      _ConceptoItem('🔐', 'Auth Guard', 'redirect global en GoRouter'),
      _ConceptoItem('🧩', 'ShellRoute', 'BottomNav persistente'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Conceptos en esta app',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.2,
          children: conceptos.map((c) => _tarjetaConcepto(c)).toList(),
        ),
      ],
    );
  }

  Widget _tarjetaConcepto(_ConceptoItem item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.titulo, style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF54C5F8))),
                Text(item.subtitulo,
                    style: const TextStyle(fontSize: 10, color: Colors.white38),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccionDemoNavegacion(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Demo: métodos de navegación',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70)),
        const SizedBox(height: 12),

        // context.go() demo
        _botonNavegacion(
          context,
          icono: Icons.swap_horiz,
          color: const Color(0xFF54C5F8),
          titulo: 'context.go(\'/catalogo\')',
          subtitulo: 'Reemplaza el stack. No se puede hacer pop.',
          onTap: () => context.go('/catalogo'),
        ),
        const SizedBox(height: 10),

        // context.push() demo
        _botonNavegacion(
          context,
          icono: Icons.add_circle_outline,
          color: const Color(0xFF01FFCB),
          titulo: 'context.push(\'/catalogo\')',
          subtitulo: 'Apila encima. Se puede hacer pop para volver.',
          onTap: () => context.push('/catalogo'),
        ),
        const SizedBox(height: 10),

        // context.goNamed() demo
        _botonNavegacion(
          context,
          icono: Icons.label_outline,
          color: const Color(0xFFFF6B9D),
          titulo: 'context.goNamed(\'futures-demo\')',
          subtitulo: 'Navegar por nombre en lugar de path.',
          onTap: () => context.goNamed('futures-demo'),
        ),
        const SizedBox(height: 10),

        // Deep Link simulado
        _botonNavegacion(
          context,
          icono: Icons.link,
          color: Colors.amber,
          titulo: 'Deep Link: /catalogo/producto/5',
          subtitulo: 'Simula una URL recibida externamente.',
          onTap: () => context.go('/catalogo/producto/5?origen=deeplink'),
        ),
      ],
    );
  }

  Widget _botonNavegacion(
    BuildContext context, {
    required IconData icono,
    required Color color,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Icon(icono, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: TextStyle(
                          fontFamily: 'monospace', fontSize: 12,
                          color: color, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitulo,
                      style: const TextStyle(fontSize: 11, color: Colors.white38)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 14),
          ],
        ),
      ),
    );
  }

  void _mostrarInfoStack(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text('📚 Stack de Navegación',
            style: TextStyle(color: Color(0xFF54C5F8))),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('El stack actual está gestionado por go_router.',
                style: TextStyle(color: Colors.white70)),
            SizedBox(height: 12),
            Text('Jerarquía actual:', style: TextStyle(
                color: Colors.white54, fontSize: 12)),
            SizedBox(height: 6),
            Text('  SIS048App (MaterialApp.router)\n'
                '  └── GoRouter\n'
                '      └── ShellRoute\n'
                '          └── ShellScaffold\n'
                '              └── HomeScreen  ◄ aquí',
                style: TextStyle(
                    fontFamily: 'monospace', fontSize: 11,
                    color: Color(0xFF01FFCB))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido', style: TextStyle(color: Color(0xFF54C5F8))),
          ),
        ],
      ),
    );
  }
}

class _ConceptoItem {
  final String emoji, titulo, subtitulo;
  const _ConceptoItem(this.emoji, this.titulo, this.subtitulo);
}
