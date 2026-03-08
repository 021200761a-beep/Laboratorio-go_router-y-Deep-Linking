// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: main.dart
// Descripción: Punto de entrada de la aplicación demo.
//              Aquí se configura el GoRouter y se conecta
//              con MaterialApp.router (Navigation 2.0).
// =============================================================

import 'package:flutter/material.dart';
import 'router/app_router.dart';

void main() {
  runApp(const SIS048App());
}

class SIS048App extends StatelessWidget {
  const SIS048App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      // ⚠️ CONCEPTO CLAVE: Se usa MaterialApp.router (NO MaterialApp)
      // para habilitar Navigation 2.0 con el RouterConfig de go_router.
      title: 'SIS048 · Nav 2.0 + Futures',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF54C5F8), // Azul Flutter oficial
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        cardColor: const Color(0xFF161B22),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF161B22),
          foregroundColor: Color(0xFF54C5F8),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      // routerConfig conecta go_router con MaterialApp
      routerConfig: appRouter,
    );
  }
}
