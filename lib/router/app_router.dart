// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: router/app_router.dart
// Descripción: Configuración CENTRAL de go_router.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ GoRouter con initialLocation
//   ✅ GoRoute con path y builder
//   ✅ Rutas con parámetros dinámicos (:id)
//   ✅ ShellRoute para layout persistente (BottomNav)
//   ✅ Redirección global (Auth Guard)
//   ✅ errorBuilder para rutas no encontradas
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/shell_scaffold.dart';
import '../screens/home_screen.dart';
import '../screens/catalogo_screen.dart';
import '../screens/producto_detalle_screen.dart';
import '../screens/perfil_screen.dart';
import '../screens/login_screen.dart';
import '../screens/futures_demo_screen.dart';
import '../screens/not_found_screen.dart';
import '../services/auth_service.dart';

// ─────────────────────────────────────────────
// INSTANCIA GLOBAL del router (patrón estándar)
// ─────────────────────────────────────────────
final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  debugLogDiagnostics: true, // 👈 imprime en consola cada navegación (útil en desarrollo)

  // ─────────────────────────────────────────────
  // REDIRECT GLOBAL: Auth Guard
  // Se ejecuta ANTES de cada navegación.
  // Si el usuario no está autenticado y no está
  // en /login, se redirige automáticamente.
  // ─────────────────────────────────────────────
  redirect: (BuildContext context, GoRouterState state) {
    final isAuthenticated = AuthService.instance.isLoggedIn;
    final isOnLogin = state.matchedLocation == '/login';

    if (!isAuthenticated && !isOnLogin) {
      // ⚠️ No autenticado → forzar ir a /login
      return '/login';
    }
    if (isAuthenticated && isOnLogin) {
      // ✅ Ya autenticado, no tiene sentido estar en /login
      return '/home';
    }
    return null; // null = sin redirección, seguir navegación normal
  },

  // ─────────────────────────────────────────────
  // RUTAS DE LA APLICACIÓN
  // ─────────────────────────────────────────────
  routes: [

    // ── RUTA FUERA DEL SHELL: Login ──────────────
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),

    // ── SHELLROUTE: Navegación con BottomNavBar ──
    // ShellRoute envuelve las rutas hijas con un
    // layout persistente (ShellScaffold).
    ShellRoute(
      builder: (context, state, child) {
        // 'child' es la pantalla activa según la ruta
        return ShellScaffold(child: child);
      },
      routes: [

        // Tab 1: Home
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),

        // Tab 2: Catálogo de productos (lista desde API)
        GoRoute(
          path: '/catalogo',
          name: 'catalogo',
          builder: (context, state) => const CatalogoScreen(),
          routes: [
            // Sub-ruta: Detalle de producto con parámetro dinámico
            // DEEP LINK: myapp://miapp.com/catalogo/producto/42
            GoRoute(
              path: 'producto/:productoId',
              name: 'producto-detalle',
              builder: (context, state) {
                // 📌 Extracción del parámetro de ruta
                final id = state.pathParameters['productoId']!;
                // Parámetro de query opcional: ?origen=deeplink
                final origen = state.uri.queryParameters['origen'] ?? 'app';
                return ProductoDetalleScreen(
                  productoId: int.parse(id),
                  origen: origen,
                );
              },
            ),
          ],
        ),

        // Tab 3: Demo de Futures y async/await
        GoRoute(
          path: '/futures',
          name: 'futures-demo',
          builder: (context, state) => const FuturesDemoScreen(),
        ),

        // Tab 4: Perfil (protegido por Auth Guard de arriba)
        GoRoute(
          path: '/perfil',
          name: 'perfil',
          builder: (context, state) => const PerfilScreen(),
        ),
      ],
    ),
  ],

  // ─────────────────────────────────────────────
  // ERROR HANDLER: ruta no encontrada
  // ─────────────────────────────────────────────
  errorBuilder: (context, state) => NotFoundScreen(
    rutaIntentada: state.uri.toString(),
  ),
);
