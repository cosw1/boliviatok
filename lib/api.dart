import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

class Sesion {
  static String? token;
  static String? usuario;

  static Future<void> cargar() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
    usuario = p.getString('usuario');
  }

  static Future<void> guardar(String t, String u) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('token', t);
    await p.setString('usuario', u);
    token = t;
    usuario = u;
  }

  static Future<void> cerrar() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('usuario');
    token = null;
    usuario = null;
  }
}

class Api {
  // Devuelve null si salió bien, o el texto del error.
  static Future<String?> _enviar(String ruta, String u, String p) async {
    final url = '$kApiBase/$ruta';
    try {
      final r = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': u, 'password': p}),
          )
          .timeout(const Duration(seconds: 20));

      dynamic d;
      try {
        d = jsonDecode(r.body);
      } catch (_) {
        return 'Respuesta inválida (código ${r.statusCode}) de:\n$url';
      }

      if (r.statusCode == 200 && d['token'] != null) {
        await Sesion.guardar(d['token'], d['username']);
        return null;
      }
      return d['error']?.toString() ?? 'Error desconocido (${r.statusCode})';
    } catch (e) {
      return 'Fallo: $e\n\nURL usada:\n$url';
    }
  }

  static Future<String?> login(String u, String p) =>
      _enviar('login.php', u, p);

  static Future<String?> registro(String u, String p) =>
      _enviar('register.php', u, p);
}
