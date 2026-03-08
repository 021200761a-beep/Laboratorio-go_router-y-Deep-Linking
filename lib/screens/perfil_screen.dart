// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/perfil_screen.dart
// Descripción: Pantalla de perfil del usuario autenticado.
//              Demuestra logout asíncrono y el Auth Guard
//              que redirige automáticamente tras cerrar sesión.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ Future asíncrono para logout
//   ✅ El Auth Guard del router detecta el cambio de estado
//   ✅ context.go() tras operación async
//   ✅ Información del estado de autenticación actual
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  bool _cerrando = false;

  Future<void> _cerrarSesion() async {
    setState(() => _cerrando = true);

    // Future asíncrono para logout
    await AuthService.instance.logout();

    if (mounted) {
      // Después del logout, el Auth Guard en app_router.dart
      // detectará isLoggedIn = false y redirigirá a /login.
      // También podemos navegar explícitamente:
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('👤 Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            // Avatar
            const CircleAvatar(
              radius: 48,
              backgroundColor: Color(0xFF54C5F8),
              child: Icon(Icons.person, size: 52, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            Text(auth.userName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            Text(auth.userEmail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 32),

            // Estado auth
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF01FFCB).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: const Color(0xFF01FFCB).withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🔐 Estado del Auth Guard',
                      style: TextStyle(
                          color: Color(0xFF01FFCB),
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    'AuthService.instance.isLoggedIn = ${auth.isLoggedIn}\n'
                    '\nEl redirect global en GoRouter evalúa\n'
                    'este valor en CADA navegación.',
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.white54,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Botón logout
            ElevatedButton.icon(
              icon: _cerrando
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.logout),
              label: Text(_cerrando ? 'Cerrando sesión...' : 'Cerrar sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _cerrando ? null : _cerrarSesion,
            ),
            const SizedBox(height: 16),
            const Text(
              'Al cerrar sesión, el Auth Guard redirigirá\n'
              'automáticamente a la pantalla de login.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
