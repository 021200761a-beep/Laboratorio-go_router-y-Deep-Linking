// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: services/auth_service.dart
// Descripción: Servicio de autenticación simulado.
//
// CONCEPTO DEMOSTRADO:
//   ✅ Singleton pattern para estado global de autenticación
//   ✅ Uso con Auth Guard en el router (redirect)
//   ✅ Future simulado para login/logout asíncrono
// =============================================================

class AuthService {
  // ── Singleton ──────────────────────────────────
  AuthService._internal();
  static final AuthService instance = AuthService._internal();

  // Estado interno de autenticación
  bool _isLoggedIn = false;
  String _userName = '';
  String _userEmail = '';

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;

  // ──────────────────────────────────────────────
  // login(): simula una petición asíncrona al servidor.
  // Retorna un Future<bool> para demostrar async/await.
  // ──────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    // Simular latencia de red (500ms)
    await Future.delayed(const Duration(milliseconds: 800));

    // Credenciales de demo (en producción nunca hacer esto 😅)
    if (email == 'estudiante@uni.edu' && password == 'flutter2024') {
      _isLoggedIn = true;
      _userName = 'Estudiante Flutter';
      _userEmail = email;
      return true;
    }
    return false;
  }

  // ──────────────────────────────────────────────
  // logout(): también asíncrono para demostrar
  // que cualquier operación de I/O debe ser async.
  // ──────────────────────────────────────────────
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _isLoggedIn = false;
    _userName = '';
    _userEmail = '';
  }
}
