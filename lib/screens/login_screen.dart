// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/login_screen.dart
// Descripción: Pantalla de login. Demuestra async/await en
//              interacción directa con el usuario + Auth Guard.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ async/await en un manejador de eventos (onPressed)
//   ✅ setState para actualizar UI durante un Future en curso
//   ✅ try/catch para capturar errores de autenticación
//   ✅ context.go() para navegar tras autenticación exitosa
//   ✅ Auth Guard: el router redirige aquí si no hay sesión
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: 'estudiante@uni.edu');
  final _passCtrl = TextEditingController(text: 'flutter2024');
  bool _cargando = false;
  String? _errorMsg;

  // ──────────────────────────────────────────────
  // _intentarLogin(): función asíncrona que se
  // ejecuta al presionar el botón.
  // Nota: los event handlers pueden ser async en Dart.
  // ──────────────────────────────────────────────
  Future<void> _intentarLogin() async {
    setState(() {
      _cargando = true;
      _errorMsg = null;
    });

    try {
      final exito = await AuthService.instance.login(
        _emailCtrl.text.trim(),
        _passCtrl.text.trim(),
      );

      if (exito && mounted) {
        // ✅ Login exitoso: redirigir a home
        // El Auth Guard del router también detectará el cambio.
        context.go('/home');
      } else {
        setState(() => _errorMsg = 'Credenciales incorrectas. Intenta de nuevo.');
      }
    } catch (e) {
      // Captura cualquier excepción lanzada por AuthService.login()
      setState(() => _errorMsg = 'Error inesperado: ${e.toString()}');
    } finally {
      // finally siempre ejecuta, haya error o no
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Icon(Icons.flutter_dash, size: 72, color: Color(0xFF54C5F8)),
              const SizedBox(height: 16),
              const Text(
                'SIS048 · Lab 1.4',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold,
                  color: Color(0xFF54C5F8),
                ),
              ),
              const Text(
                'go_router + Futures',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.white54),
              ),
              const SizedBox(height: 48),

              // ── CAJA DE CREDENCIALES DE DEMO ─────────
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF01FFCB).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF01FFCB), width: 1),
                ),
                child: const Column(
                  children: [
                    Text('💡 Credenciales de demo',
                        style: TextStyle(color: Color(0xFF01FFCB), fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Email: estudiante@uni.edu',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('Password: flutter2024',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Campos de texto
              TextField(
                controller: _emailCtrl,
                decoration: _inputDecoration('Email', Icons.email_outlined),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                decoration: _inputDecoration('Contraseña', Icons.lock_outlined),
                obscureText: true,
              ),
              const SizedBox(height: 8),

              // Mensaje de error
              if (_errorMsg != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(_errorMsg!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center),
                ),
              const SizedBox(height: 16),

              // Botón de login: muestra indicador mientras el Future corre
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF54C5F8),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _cargando ? null : _intentarLogin,
                child: _cargando
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black,
                        ),
                      )
                    : const Text('Ingresar', style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF54C5F8)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF54C5F8)),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
