import 'auth_page.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BoliviaTokApp());
}

class BoliviaTokApp extends StatelessWidget {
  const BoliviaTokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoliviaTok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const AuthGate(),
    );
  }
}

class VideoData {
  final String url;
  final String user;
  final String title;
  const VideoData(this.url, this.user, this.title);
}

// Videos de ejemplo. Luego los cambiaremos por tu propio servidor.
const List<VideoData> kVideos = [
  VideoData(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    '@abeja_orureña',
    'Una abeja trabajando 🐝',
  ),
  VideoData(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    '@mariposa_yungas',
    'Mariposa en los Yungas 🦋',
  ),
  VideoData(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    '@lapaz_vive',
    'Saludos desde La Paz 🇧🇴',
  ),
];

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _current = 0;
  bool _ahorro = true;
  bool _enDatosMoviles = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final red = await Connectivity().checkConnectivity();
    if (!mounted) return;
    setState(() {
      _ahorro = prefs.getBool('ahorro') ?? true;
      _enDatosMoviles = !red.contains(ConnectivityResult.wifi);
    });
  }

  Future<void> _cambiarAhorro() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _ahorro = !_ahorro);
    await prefs.setBool('ahorro', _ahorro);
  }

  @override
  Widget build(BuildContext context) {
    // Con ahorro activado y datos móviles: el video solo carga al tocarlo.
    final autoplay = !(_ahorro && _enDatosMoviles);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: kVideos.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, i) => VideoItem(
              key: ValueKey('video_$i'),
              data: kVideos[i],
              isActive: i == _current,
              autoplay: autoplay,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'BoliviaTok',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _cambiarAhorro,
                    icon: Icon(
                      _ahorro ? Icons.data_saver_on : Icons.data_saver_off,
                      color: _ahorro ? Colors.greenAccent : Colors.white70,
                    ),
                    label: Text(
                      _ahorro ? 'Ahorro ON' : 'Ahorro OFF',
                      style: TextStyle(
                        color: _ahorro ? Colors.greenAccent : Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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

  // Libera el video al salir de pantalla: ahorra memoria y datos.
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

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final listo = c != null && c.value.isInitialized;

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
                  width: c.value.size.width,
                  height: c.value.size.height,
                  child: VideoPlayer(c),
                ),
              ),
            if (_cargando)
              const Center(child: CircularProgressIndicator()),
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
            Positioned(
              left: 16,
              bottom: 32,
              right: 90,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.data.user,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(widget.data.title),
                ],
              ),
            ),
            Positioned(
              right: 12,
              bottom: 40,
              child: IconButton(
                iconSize: 38,
                onPressed: () => setState(() => _like = !_like),
                icon: Icon(
                  _like ? Icons.favorite : Icons.favorite_border,
                  color: _like ? Colors.redAccent : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
