// =============================================================
// SIS048 - Desarrollo de Software II | Lab 1.4
// Archivo: screens/futures_demo_screen.dart
// Descripción: Pantalla educativa interactiva para demostrar
//              visualmente los estados y comportamientos
//              de los Futures en Dart.
//
// CONCEPTOS DEMOSTRADOS:
//   ✅ Future exitoso vs Future con error (side-by-side)
//   ✅ Future.delayed para visualizar el estado waiting
//   ✅ async/await con try/catch/finally
//   ✅ Future.wait para carga paralela
//   ✅ Estados de FutureBuilder: waiting, error, data
// =============================================================

import 'package:flutter/material.dart';
import '../services/api_service.dart';

// Estado de cada experimento de Future
enum EstadoFuture { idle, cargando, exito, error }

class FuturesDemoScreen extends StatefulWidget {
  const FuturesDemoScreen({super.key});

  @override
  State<FuturesDemoScreen> createState() => _FuturesDemoScreenState();
}

class _FuturesDemoScreenState extends State<FuturesDemoScreen> {
  final ApiService _api = ApiService();

  // Estado individual de cada demo
  EstadoFuture _estadoExitoso = EstadoFuture.idle;
  EstadoFuture _estadoError = EstadoFuture.idle;
  EstadoFuture _estadoParalelo = EstadoFuture.idle;

  String _resultadoExitoso = '';
  String _resultadoError = '';
  List<String> _resultadoParalelo = [];

  // ──────────────────────────────────────────────
  // Demo 1: Future exitoso
  // ──────────────────────────────────────────────
  Future<void> _ejecutarFutureExitoso() async {
    setState(() {
      _estadoExitoso = EstadoFuture.cargando;
      _resultadoExitoso = '';
    });

    try {
      // await suspende esta función hasta que el Future complete.
      // El widget sigue siendo responsive durante la espera.
      final resultado = await _api.futureExitoso(segundos: 2);
      setState(() {
        _estadoExitoso = EstadoFuture.exito;
        _resultadoExitoso = resultado;
      });
    } catch (e) {
      setState(() {
        _estadoExitoso = EstadoFuture.error;
        _resultadoExitoso = e.toString();
      });
    }
  }

  // ──────────────────────────────────────────────
  // Demo 2: Future que falla
  // ──────────────────────────────────────────────
  Future<void> _ejecutarFutureConError() async {
    setState(() {
      _estadoError = EstadoFuture.cargando;
      _resultadoError = '';
    });

    try {
      await _api.futureConError();
      // Esta línea NUNCA se ejecuta porque el Future lanza excepción
      setState(() => _estadoError = EstadoFuture.exito);
    } catch (e) {
      // El catch captura la Exception lanzada por el Future
      setState(() {
        _estadoError = EstadoFuture.error;
        _resultadoError = e.toString();
      });
    }
    // finally ejecuta siempre, sea éxito o error
  }

  // ──────────────────────────────────────────────
  // Demo 3: Future.wait (paralelo)
  // ──────────────────────────────────────────────
  Future<void> _ejecutarFuturesEnParalelo() async {
    setState(() {
      _estadoParalelo = EstadoFuture.cargando;
      _resultadoParalelo = [];
    });

    try {
      // Todos los Futures inician al mismo tiempo.
      // Tiempo total = 3s (el más lento), NO 1+2+3=6s
      final resultados = await _api.futuresEnParalelo();
      setState(() {
        _estadoParalelo = EstadoFuture.exito;
        _resultadoParalelo = resultados;
      });
    } catch (e) {
      setState(() => _estadoParalelo = EstadoFuture.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('⚡ Demo: Futures en Dart'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bannerExplicacion(),
            const SizedBox(height: 20),

            // Demo 1
            _tarjetaDemo(
              titulo: '1️⃣  Future exitoso (2 segundos)',
              descripcion:
                  'await _api.futureExitoso()\n→ Completa con un String después de 2s',
              estado: _estadoExitoso,
              resultado: _resultadoExitoso,
              colorExito: const Color(0xFF01FFCB),
              onEjecutar: _ejecutarFutureExitoso,
            ),
            const SizedBox(height: 16),

            // Demo 2
            _tarjetaDemo(
              titulo: '2️⃣  Future con error (2 segundos)',
              descripcion:
                  'await _api.futureConError()\n→ Lanza Exception → capturado por catch()',
              estado: _estadoError,
              resultado: _resultadoError,
              colorExito: const Color(0xFFFF6B9D),
              onEjecutar: _ejecutarFutureConError,
            ),
            const SizedBox(height: 16),

            // Demo 3
            _tarjetaParalelo(),
            const SizedBox(height: 24),

            // Tabla resumen de estados
            _tablaEstados(),
          ],
        ),
      ),
    );
  }

  Widget _bannerExplicacion() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF54C5F8).withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF54C5F8).withOpacity(0.3)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('⚡ ¿Qué es un Future?',
              style: TextStyle(
                  color: Color(0xFF54C5F8), fontWeight: FontWeight.bold, fontSize: 14)),
          SizedBox(height: 6),
          Text(
            'Un Future<T> es una promesa de un valor (o error) que '
            'llegará en el futuro. Dart no bloquea el hilo principal '
            'mientras espera: el event loop sigue procesando eventos.',
            style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaDemo({
    required String titulo,
    required String descripcion,
    required EstadoFuture estado,
    required String resultado,
    required Color colorExito,
    required VoidCallback onEjecutar,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _colorBorde(estado, colorExito)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          Text(descripcion,
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 11, color: Colors.white38)),
          const SizedBox(height: 12),

          // Indicador de estado
          Row(
            children: [
              _indicadorEstado(estado, colorExito),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: estado == EstadoFuture.cargando ? null : onEjecutar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorExito.withOpacity(0.15),
                  foregroundColor: colorExito,
                  side: BorderSide(color: colorExito.withOpacity(0.5)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Text(
                  estado == EstadoFuture.cargando ? 'Esperando...' : 'Ejecutar Future',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),

          // Resultado
          if (resultado.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(resultado,
                  style: TextStyle(
                      fontFamily: 'monospace', fontSize: 11,
                      color: estado == EstadoFuture.error ? Colors.redAccent : colorExito)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tarjetaParalelo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _colorBorde(_estadoParalelo, Colors.amber)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('3️⃣  Future.wait() — 3 Futures en paralelo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          const Text(
            'await Future.wait([fut1(1s), fut2(2s), fut3(3s)])\n'
            '→ Tiempo total = 3s (NO 6s en secuencia)',
            style: TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.white38),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _indicadorEstado(_estadoParalelo, Colors.amber),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _estadoParalelo == EstadoFuture.cargando
                    ? null : _ejecutarFuturesEnParalelo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.withOpacity(0.12),
                  foregroundColor: Colors.amber,
                  side: BorderSide(color: Colors.amber.withOpacity(0.5)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Text(
                  _estadoParalelo == EstadoFuture.cargando
                      ? 'Ejecutando 3 Futures...' : 'Ejecutar Future.wait()',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          if (_resultadoParalelo.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._resultadoParalelo.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.amber, size: 14),
                  const SizedBox(width: 6),
                  Text(r, style: const TextStyle(
                      color: Colors.amber, fontSize: 12, fontFamily: 'monospace')),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _indicadorEstado(EstadoFuture estado, Color color) {
    return switch (estado) {
      EstadoFuture.idle => const Chip(
          label: Text('idle', style: TextStyle(fontSize: 10)),
          backgroundColor: Colors.white10,
        ),
      EstadoFuture.cargando => SizedBox(
          width: 20, height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
      EstadoFuture.exito => Chip(
          label: const Text('✅ completed', style: TextStyle(fontSize: 10)),
          backgroundColor: color.withOpacity(0.15),
          side: BorderSide(color: color),
        ),
      EstadoFuture.error => const Chip(
          label: Text('❌ error', style: TextStyle(fontSize: 10)),
          backgroundColor: Colors.redAccent,
        ),
    };
  }

  Color _colorBorde(EstadoFuture estado, Color colorExito) {
    return switch (estado) {
      EstadoFuture.idle => Colors.white12,
      EstadoFuture.cargando => colorExito.withOpacity(0.5),
      EstadoFuture.exito => colorExito,
      EstadoFuture.error => Colors.redAccent,
    };
  }

  Widget _tablaEstados() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📋 Resumen: ConnectionState en FutureBuilder',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 12),
          _filaTabla('waiting', '⏳ Future en progreso', const Color(0xFF54C5F8)),
          _filaTabla('done + hasData', '✅ Future completó con valor', const Color(0xFF01FFCB)),
          _filaTabla('done + hasError', '❌ Future lanzó una excepción', Colors.redAccent),
          _filaTabla('none', '🔵 Sin Future asignado', Colors.white38),
        ],
      ),
    );
  }

  Widget _filaTabla(String estado, String descripcion, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 130,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(estado,
                style: TextStyle(
                    fontFamily: 'monospace', fontSize: 11,
                    color: color, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(descripcion,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
