import 'package:flutter/material.dart';

import 'api.dart';
import 'main.dart';

// Decide: si ya hay sesión guardada va al feed, si no al login.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<void> _f = Sesion.cargar();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _f,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Sesion.token != null ? const FeedPage() : const AuthPage();
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _u = TextEditingController();
  final _p = TextEditingController();
  bool _registro = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _u.dispose();
    _p.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final u = _u.text.trim();
    final p = _p.text;
    if (u.isEmpty || p.isEmpty) {
      setState(() => _error = 'Escribe usuario y clave');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    final err = _registro ? await Api.registro(u, p) : await Api.login(u, p);
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const FeedPage()),
      );
    } else {
      setState(() {
        _cargando = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'BoliviaTok 🇧🇴',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _u,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Usuario',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _p,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Clave',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _cargando ? null : _enviar,
                    child: _cargando
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_registro ? 'Crear cuenta' : 'Entrar'),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _registro = !_registro;
                    _error = null;
                  }),
                  child: Text(
                    _registro
                        ? 'Ya tengo cuenta: entrar'
                        : 'No tengo cuenta: registrarme',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
