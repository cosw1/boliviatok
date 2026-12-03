import 'package:flutter/material.dart';

import 'api.dart';
import 'auth_page.dart';
import 'feed_page.dart';
import 'models.dart';

// Pantalla principal: barra inferior + las secciones.
// Se llama FeedPage para que auth_page.dart siga funcionando sin cambios.
class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _i = 0;

  Widget _cuerpo() {
    switch (_i) {
      case 1:
        return const _Pronto(
          Icons.people_outline,
          'Amigos',
          'Aquí verás a tus amigos y sus videos.',
        );
      case 3:
        return const _Pronto(
          Icons.chat_bubble_outline,
          'Mensajes',
          'Los mensajes llegan en una próxima etapa.',
        );
      case 4:
        return const PerfilPage();
      default:
        return const ForYouFeed();
    }
  }

  Widget _item(IconData icono, IconData iconoSel, String texto, int idx) {
    final sel = _i == idx;
    final color = sel ? Colors.white : Colors.white60;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _i = idx),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(sel ? iconoSel : icono, size: 26, color: color),
            const SizedBox(height: 2),
            Text(
              texto,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mas() {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => aviso(context, 'Subir videos llega en la próxima etapa'),
        child: Center(
          child: SizedBox(
            width: 50,
            height: 32,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  child: Container(
                    width: 40,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF25F4EE),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: Container(
                    width: 40,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFE2C55),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 40,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.add, color: Colors.black, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _cuerpo(),
      bottomNavigationBar: Container(
        color: Colors.black,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                _item(Icons.home_outlined, Icons.home, 'Inicio', 0),
                _item(Icons.people_outline, Icons.people, 'Amigos', 1),
                _mas(),
                _item(
                  Icons.chat_bubble_outline,
                  Icons.chat_bubble,
                  'Mensajes',
                  3,
                ),
                _item(Icons.person_outline, Icons.person, 'Perfil', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pronto extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String texto;

  const _Pronto(this.icono, this.titulo, this.texto);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: Colors.white54),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _dato(String numero, String texto) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Column(
      children: [
        Text(
          numero,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(texto, style: const TextStyle(color: Colors.white60)),
      ],
    ),
  );
}

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = Sesion.usuario ?? 'usuario';
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: Colors.grey.shade800,
              child: Text(
                u.isNotEmpty ? u[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '@$u',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _dato('0', 'Siguiendo'),
                _dato('0', 'Seguidores'),
                _dato('0', 'Me gusta'),
              ],
            ),
            const SizedBox(height: 28),
            OutlinedButton.icon(
              onPressed: () async {
                await Sesion.cerrar();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthPage()),
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
