// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/shell_scaffold.dart
// Descripción: Layout persistente para ShellRoute.
//              Este widget se mantiene vivo mientras el usuario
//              navega entre los tabs del BottomNavigationBar.
//
// CONCEPTO DEMOSTRADO:
//   ✅ ShellRoute: child es la pantalla activa según la ruta
//   ✅ context.go() para navegación entre tabs (reemplaza stack)
//   ✅ GoRouterState para detectar la tab activa
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellScaffold extends StatelessWidget {
  final Widget child;

  const ShellScaffold({super.key, required this.child});

  // Mapeo de rutas a índices del BottomNavigationBar
  static const _tabs = [
    '/home',
    '/catalogo',
    '/futures',
    '/perfil',
  ];

  // Determina el índice activo según la ruta actual
  int _indexActual(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (int i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final indexActual = _indexActual(context);

    return Scaffold(
      // ── El contenido cambia, la barra no ──────────
      // 'child' es inyectado por ShellRoute con la
      // pantalla correspondiente a la ruta activa.
      body: child,

      bottomNavigationBar: NavigationBar(
        selectedIndex: indexActual,
        backgroundColor: const Color(0xFF161B22),
        indicatorColor: const Color(0xFF54C5F8).withOpacity(0.2),
        onDestinationSelected: (index) {
          // context.go() reemplaza el stack: ideal para tabs
          // ya que no queremos acumular historial de tabs.
          context.go(_tabs[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF54C5F8)),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store, color: Color(0xFF54C5F8)),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt, color: Color(0xFF54C5F8)),
            label: 'Futures',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFF54C5F8)),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
