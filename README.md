# SIS048 — Lab 1.4: Navegación con go_router y Futures

## Descripción
Aplicación Flutter de demostración pedagógica para la sesión teórico-práctica
de la Unidad 1.4: Navegación y Consumo de APIs.

## Requisitos
- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Conexión a internet (consume JSONPlaceholder API)

## Instalación y ejecución
```bash
flutter pub get
flutter run
```

## Credenciales de demo
- Email:    estudiante@uni.edu
- Password: flutter2024

---

## Estructura del proyecto

```
lib/
├── main.dart                          ← MaterialApp.router (Navigation 2.0)
├── router/
│   └── app_router.dart                ← GoRouter: rutas, ShellRoute, Auth Guard
├── models/
│   ├── producto.dart                  ← Modelo con factory fromJson()
│   └── comentario.dart               ← Modelo de comentario
├── services/
│   ├── auth_service.dart             ← Singleton de autenticación (async)
│   └── api_service.dart              ← HTTP + Futures + Future.wait()
└── screens/
    ├── shell_scaffold.dart            ← Layout persistente (ShellRoute)
    ├── login_screen.dart             ← async/await en login + Auth Guard
    ├── home_screen.dart              ← go() vs push() vs goNamed()
    ├── catalogo_screen.dart          ← FutureBuilder + lista desde API
    ├── producto_detalle_screen.dart  ← Future.wait() + deep linking
    ├── futures_demo_screen.dart      ← Demo interactiva de Futures
    ├── perfil_screen.dart            ← Logout async + redirect
    └── not_found_screen.dart         ← errorBuilder 404
```

---

## Conceptos demostrados por pantalla

| Pantalla           | Concepto principal                               |
|--------------------|--------------------------------------------------|
| login_screen       | async/await en handler de UI, try/catch/finally  |
| home_screen        | go() vs push() vs goNamed(), Stack explicado     |
| catalogo_screen    | FutureBuilder, initState, 3 estados del snapshot |
| producto_detalle   | Future.wait(), parámetros de ruta, deep linking  |
| futures_demo       | Future.delayed, error handling, Future.wait()    |
| perfil_screen      | logout async, Auth Guard redirect automático     |
| not_found_screen   | errorBuilder en GoRouter                         |

---

## Deep Linking manual (simulado en app)
Desde HomeScreen, el botón "Deep Link" navega a:
```
/catalogo/producto/5?origen=deeplink
```
Esto simula el comportamiento de una URL externa recibida por el SO.

## API utilizada
JSONPlaceholder — https://jsonplaceholder.typicode.com
API REST pública, gratuita y sin autenticación. Ideal para prototipos educativos.
