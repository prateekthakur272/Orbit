import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/src/rust/api/apps.dart' as apps;
import 'package:orbit_flutter/ui/common.dart';
import 'package:orbit_flutter/ui/theme.dart';

/// An installed app's real icon (read from its bundle in Rust, cached per path), with a generic
/// icon while loading or when the bundle has no readable `.icns`.
class AppIconView extends StatelessWidget {
  const AppIconView(this.appPath, {super.key, this.size = 32});
  final String appPath;
  final double size;

  static final Map<String, Future<Uint8List?>> _cache = {};

  static Future<Uint8List?> _load(String path) => _cache.putIfAbsent(path, () async {
        try {
          return await apps.appIconPng(appPath: path);
        } catch (_) {
          return null;
        }
      });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fallback = IconTile(Icons.apps_rounded, p.accent, size: size);
    return SizedBox(
      width: size,
      height: size,
      child: FutureBuilder<Uint8List?>(
        future: _load(appPath),
        builder: (_, snap) {
          final bytes = snap.data;
          if (bytes == null) return fallback;
          return Image.memory(
            bytes, width: size, height: size, filterQuality: FilterQuality.medium, gaplessPlayback: true,
            // Keep the generic icon until the real one has decoded, so rows never flash empty.
            frameBuilder: (_, child, frame, sync) => (frame == null && !sync) ? fallback : child,
            errorBuilder: (_, _, _) => fallback,
          );
        },
      ),
    );
  }
}
