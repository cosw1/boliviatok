import 'package:flutter/material.dart';

const sombra = [Shadow(blurRadius: 6, color: Colors.black87)];

void aviso(BuildContext context, String texto) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(content: Text(texto), duration: const Duration(seconds: 2)),
  );
}

String contar(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

class VideoData {
  final String url;
  final String user;
  final String title;
  final int likes;
  final int comments;
  final int saves;
  final int shares;

  const VideoData(
    this.url,
    this.user,
    this.title, {
    this.likes = 0,
    this.comments = 0,
    this.saves = 0,
    this.shares = 0,
  });
}

// Videos de ejemplo. Si ya pusiste tus propios enlaces, pégalos aquí.
const List<VideoData> kVideos = [
  VideoData(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    '@abeja_orureña',
    'Una abeja trabajando 🐝 #naturaleza #bolivia',
    likes: 521,
    comments: 12,
    saves: 169,
    shares: 338,
  ),
  VideoData(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    '@mariposa_yungas',
    'Mariposa en los Yungas 🦋 #yungas',
    likes: 1200,
    comments: 48,
    saves: 90,
    shares: 25,
  ),
  VideoData(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    '@lapaz_vive',
    'Saludos desde La Paz 🇧🇴',
  ),
];
