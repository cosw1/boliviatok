import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import 'models.dart';

class VideoItem extends StatefulWidget {
  final VideoData data;
  final bool isActive;
  final bool autoplay;

  const VideoItem({
    super.key,
    required this.data,
    required this.isActive,
    required this.autoplay,
  });

  @override
  State<VideoItem> createState() => _VideoItemState();
}

class _VideoItemState extends State<VideoItem> {
  VideoPlayerController? _c;
  bool _cargando = false;
  bool _error = false;
  bool _like = false;
  bool _guardado = false;
  bool _sigo = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive && widget.autoplay) _iniciar();
  }

  @override
  void didUpdateWidget(covariant VideoItem old) {
    super.didUpdateWidget(old);
    if (widget.isActive != old.isActive) {
      if (widget.isActive) {
        if (widget.autoplay) _iniciar();
      } else {
        _detener();
      }
    }
  }

  Future<void> _iniciar() async {
    if (_c != null) return;
    setState(() {
      _cargando = true;
      _error = false;
    });
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.data.url));
    _c = c;
    try {
      await c.initialize();
      await c.setLooping(true);
      await c.play();
    } catch (_) {
      _error = true;
    }
    if (!mounted) {
      c.dispose();
      return;
    }
    setState(() => _cargando = false);
  }

  void _detener() {
    _c?.dispose();
    _c = null;
    if (mounted) {
      setState(() {
        _cargando = false;
        _error = false;
      });
    }
  }

  void _tocar() {
    final c = _c;
    if (c == null) {
      _iniciar();
    } else if (c.value.isInitialized) {
      setState(() {
        c.value.isPlaying ? c.pause() : c.play();
      });
    }
  }

  void _comentarios() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B1B1F),
      builder: (_) => const SizedBox(
        height: 260,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Comentarios\n\nLlegan en la próxima etapa y se guardarán en tu servidor.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _compartir() async {
    await Clipboard.setData(ClipboardData(text: widget.data.url));
    if (!mounted) return;
    aviso(context, 'Enlace del video copiado');
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  Widget _avatar() {
    final nombre = widget.data.user.replaceAll('@', '');
    final inicial = nombre.isEmpty ? '?' : nombre[0].toUpperCase();
    return SizedBox(
      width: 56,
      height: 70,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: Colors.grey.shade800,
              child: Text(
                inicial,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          if (!_sigo)
            Positioned(
              bottom: 0,
              child: GestureDetector(
                onTap: () {
                  setState(() => _sigo = true);
                  aviso(context, 'Ahora sigues a ${widget.data.user}');
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFE2C55),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 16, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _accion(
    IconData icono,
    String texto,
    VoidCallback onTap, {
    Color color = Colors.white,
    bool voltear = false,
  }) {
    Widget ic = Icon(icono, size: 36, color: color, shadows: sombra);
    if (voltear) ic = Transform.flip(flipX: true, child: ic);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ic,
            const SizedBox(height: 2),
            Text(
              texto,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                shadows: sombra,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final listo = c != null && c.value.isInitialized;
    final d = widget.data;

    return GestureDetector(
      onTap: _tocar,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (listo)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: c!.value.size.width,
                  height: c.value.size.height,
                  child: VideoPlayer(c),
                ),
              ),
            if (_cargando) const Center(child: CircularProgressIndicator()),
            if (listo && !c!.value.isPlaying)
              const Center(
                child: Icon(Icons.play_arrow, size: 90, color: Colors.white54),
              ),
            if (!listo && !_cargando)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _error ? Icons.error_outline : Icons.play_circle_fill,
                      size: 72,
                      color: Colors.white70,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error
                          ? 'No se pudo cargar. Toca para reintentar'
                          : 'Toca para reproducir\n(modo ahorro de datos)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

            // Columna derecha
            Positioned(
              right: 8,
              bottom: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _avatar(),
                  _accion(
                    Icons.favorite,
                    contar(d.likes + (_like ? 1 : 0)),
                    () => setState(() => _like = !_like),
                    color: _like ? const Color(0xFFFE2C55) : Colors.white,
                  ),
                  _accion(Icons.sms, contar(d.comments), _comentarios),
                  _accion(
                    Icons.bookmark,
                    contar(d.saves + (_guardado ? 1 : 0)),
                    () => setState(() => _guardado = !_guardado),
                    color:
                        _guardado ? const Color(0xFFFFC107) : Colors.white,
                  ),
                  _accion(
                    Icons.reply,
                    contar(d.shares),
                    _compartir,
                    voltear: true,
                  ),
                  const SizedBox(height: 8),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey.shade900,
                    child: const Icon(Icons.music_note, size: 20),
                  ),
                ],
              ),
            ),

            // Información abajo a la izquierda
            Positioned(
              left: 12,
              right: 84,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    d.user,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      shadows: sombra,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    d.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, shadows: sombra),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.music_note, size: 16, shadows: sombra),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Sonido original · ${d.user}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            shadows: sombra,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Barra de progreso
            if (listo)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: VideoProgressIndicator(
                  c!,
                  allowScrubbing: true,
                  padding: EdgeInsets.zero,
                  colors: const VideoProgressColors(
                    playedColor: Colors.white,
                    bufferedColor: Colors.white30,
                    backgroundColor: Colors.white12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
