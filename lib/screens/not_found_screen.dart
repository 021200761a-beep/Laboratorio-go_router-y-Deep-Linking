// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/not_found_screen.dart
// Descripción: Pantalla de error para rutas no encontradas.
//
// CONCEPTO DEMOSTRADO:
//   ✅ errorBuilder en GoRouter para manejar rutas inválidas
//   ✅ context.go() para navegar a una ruta válida desde el error
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotFoundScreen extends StatelessWidget {
  final String rutaIntentada;

  const NotFoundScreen({super.key, required this.rutaIntentada});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('404', style: TextStyle(
                  fontSize: 72, fontWeight: FontWeight.bold,
                  color: Color(0xFF54C5F8))),
              const Text('Ruta no encontrada',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(rutaIntentada,
                    style: const TextStyle(
                        fontFamily: 'monospace', fontSize: 13,
                        color: Color(0xFFFF6B9D))),
              ),
              const SizedBox(height: 8),
              const Text(
                'go_router llamó a errorBuilder porque\n'
                'ninguna GoRoute coincidió con esta URL.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text('Ir al inicio'),
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF54C5F8),
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
