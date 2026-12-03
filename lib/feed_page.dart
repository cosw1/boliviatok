import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'video_item.dart';

class ForYouFeed extends StatefulWidget {
  const ForYouFeed({super.key});

  @override
  State<ForYouFeed> createState() => _ForYouFeedState();
}

class _ForYouFeedState extends State<ForYouFeed> {
  int _current = 0;
  int _tab = 1; // 0 = Siguiendo, 1 = Para ti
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
    if (!mounted) return;
    aviso(context, _ahorro ? 'Ahorro de datos: ACTIVADO' : 'Ahorro de datos: apagado');
  }

  Widget _pestana(String texto, int i) {
    final sel = _tab == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _tab = i;
        _current = 0;
      }),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texto,
            style: TextStyle(
              fontSize: 17,
              fontWeight: sel ? FontWeight.bold : FontWeight.w500,
              color: sel ? Colors.white : Colors.white70,
              shadows: sombra,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 28,
            height: 2,
            color: sel ? Colors.white : Colors.transparent,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Con ahorro activado y datos móviles: el video solo carga al tocarlo.
    final autoplay = !(_ahorro && _enDatosMoviles);

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: _tab == 1
                ? PageView.builder(
                    scrollDirection: Axis.vertical,
                    itemCount: kVideos.length,
                    onPageChanged: (i) => setState(() => _current = i),
                    itemBuilder: (context, i) => VideoItem(
                      key: ValueKey('video_$i'),
                      data: kVideos[i],
                      isActive: i == _current,
                      autoplay: autoplay,
                    ),
                  )
                : const Center(
                    child: Text(
                      'Aquí verás los videos de quienes sigues.\n(Llega con la etapa de "Seguir")',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => aviso(context, 'LIVE llega en una etapa futura'),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.live_tv_outlined, size: 26, shadows: sombra),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            shadows: sombra,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _pestana('Siguiendo', 0),
                        const SizedBox(width: 20),
                        _pestana('Para ti', 1),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _cambiarAhorro,
                    child: Icon(
                      _ahorro ? Icons.data_saver_on : Icons.data_saver_off,
                      size: 26,
                      color: _ahorro ? Colors.greenAccent : Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () => aviso(context, 'La búsqueda llega pronto'),
                    child: const Icon(Icons.search, size: 28, shadows: sombra),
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
