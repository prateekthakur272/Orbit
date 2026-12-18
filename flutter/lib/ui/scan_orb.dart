import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// An animated solar system shown while a scan runs.
class ScanOrb extends StatefulWidget {
  const ScanOrb({super.key, required this.count, required this.detail, required this.startedAt, this.size = 340});
  final int count;
  final String detail;
  final DateTime startedAt;
  final double size;

  @override
  State<ScanOrb> createState() => _ScanOrbState();
}

class _Planet {
  const _Planet(this.name, this.radius, this.size, this.period, this.phase, this.color, {this.ring = false});
  final String name;
  final double radius, size, period, phase;
  final Color color;
  final bool ring;
}

// Planet colours come from the app icon's palette: blues, teals and a touch of violet.
const _planets = [
  _Planet('Mercury', 0.20, 5, 4, 0.3, Color(0xFF8EA2C4)),
  _Planet('Venus', 0.29, 8, 7, 2.1, Color(0xFF7FB2FF)),
  _Planet('Earth', 0.39, 9, 11, 4.0, Color(0xFF4B94EE)),
  _Planet('Mars', 0.49, 7, 15, 1.2, Color(0xFF8E7CFF)),
  _Planet('Jupiter', 0.62, 14, 24, 5.0, Color(0xFF2F6FD0)),
  _Planet('Saturn', 0.76, 12, 34, 3.3, Color(0xFFA7C8FF), ring: true),
  _Planet('Neptune', 0.89, 9, 46, 0.8, Color(0xFF2DD4C0)),
];

/// The app icon's space backdrop (navy, lighter at the top).
const _spaceTop = Color(0xFF3A4863);
const _spaceBottom = Color(0xFF0F1B33);
const _starColor = Color(0xFFD6E4FF);


class _ScanOrbState extends State<ScanOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 1000))..repeat();
  Offset? _hover;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_spaceTop, _spaceBottom]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: MouseRegion(
            onHover: (e) => _hover = e.localPosition,
            onExit: (_) => _hover = null,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => CustomPaint(
                size: Size(widget.size, widget.size * 0.62),
                painter: _OrbPainter(_c.value * 1000, _hover, _starColor, Colors.white),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 18),
      StreamBuilder<int>(
        stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
        builder: (_, _) => Text(
          'Scanning · ${DateTime.now().difference(widget.startedAt).inSeconds}s · ${widget.count} found',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      const SizedBox(height: 6),
      Text('Looking at', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant.withValues(alpha: 0.7))),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Text(widget.detail.isEmpty ? 'Starting…' : widget.detail,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: 'Menlo', fontSize: 13, color: cs.onSurfaceVariant)),
      ),
    ]);
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.t, this.hover, this.dim, this.fg);
  final double t;
  final Offset? hover;
  final Color dim, fg;

  static const double tilt = 0.5;

  Offset _pt(double a, double rx, Offset o) => Offset(o.dx + rx * math.cos(a), o.dy + rx * tilt * math.sin(a));

  void _sphere(Canvas c, Offset pos, double r, Color color) {
    c.drawOval(Rect.fromLTWH(pos.dx - r * 0.9, pos.dy + r * 0.9, r * 1.8, r * 0.5), Paint()..color = Colors.black.withValues(alpha: 0.12));
    c.drawCircle(
      pos, r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4), radius: 0.95,
          colors: [Colors.white.withValues(alpha: 0.85), color, color.withValues(alpha: 0.55)],
        ).createShader(Rect.fromCircle(center: pos, radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final scale = size.width / 300;

    // Starfield: twinkles and drifts slightly against the pointer.
    final look = hover == null ? Offset.zero : Offset((hover!.dx - c.dx) / r, (hover!.dy - c.dy) / r);
    for (var i = 0; i < 70; i++) {
      final sx = (i * 0.6180339887) % 1, sy = (i * 0.7548776662) % 1;
      final layer = 1.0 + (i % 3);
      final x = (sx * size.width + look.dx * -4 * layer) % size.width;
      final y = sy * size.height + look.dy * -4 * layer;
      final a = 0.25 + 0.5 * (0.5 + 0.5 * math.sin(t * (0.8 + (i % 3)) + i * 1.7));
      canvas.drawCircle(Offset(x, y), 0.6 + (i % 3) * 0.35, Paint()..color = dim.withValues(alpha: a));
    }

    // A shooting star every few seconds.
    final cycle = t / 7, k = cycle.floorToDouble(), f = cycle - k;
    if (f < 0.1) {
      final sx = size.width * (0.15 + 0.5 * ((k * 0.618) % 1));
      final head = Offset(sx + f * 900, 10 + f * 500);
      final tail = Offset(head.dx - 50, head.dy - 28);
      canvas.drawLine(tail, head, Paint()
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: [Colors.transparent, dim.withValues(alpha: 0.8)]).createShader(Rect.fromPoints(tail, head)));
    }

    final bodies = _planets.map((p) {
      final a = t * 2 * math.pi / p.period + p.phase;
      return (p: p, pos: _pt(a, r * p.radius, c), depth: 0.78 + 0.22 * math.sin(a), a: a);
    }).toList();

    String? hit;
    if (hover != null) {
      var best = double.infinity;
      for (final b in bodies) {
        final d = (b.pos - hover!).distance;
        if (d < best && d < 28) {
          best = d;
          hit = b.p.name;
        }
      }
    }

    // Orbit paths and a fading trail behind each planet.
    for (final b in bodies) {
      final rx = r * b.p.radius;
      final on = b.p.name == hit;
      canvas.drawOval(
        Rect.fromLTWH(c.dx - rx, c.dy - rx * tilt, rx * 2, rx * 2 * tilt),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = on ? 1.5 : 0.5
          ..color = on ? b.p.color.withValues(alpha: 0.8) : dim.withValues(alpha: 0.35),
      );
      const steps = 18;
      for (var i = 0; i < steps; i++) {
        canvas.drawLine(
          _pt(b.a - 0.7 * (i + 1) / steps, rx, c), _pt(b.a - 0.7 * i / steps, rx, c),
          Paint()
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round
            ..color = b.p.color.withValues(alpha: 0.7 * (1 - i / steps)),
        );
      }
    }

    // Asteroid belt between Mars and Jupiter.
    for (var i = 0; i < 48; i++) {
      final a = i * 0.1309 + t * 0.05;
      final jitter = ((i * 37) % 11 - 5) * 0.9;
      canvas.drawCircle(_pt(a, r * 0.555 + jitter, c), (0.7 + (i % 3) * 0.3) * scale, Paint()..color = dim.withValues(alpha: 0.7));
    }

    void draw(Iterable<({_Planet p, Offset pos, double depth, double a})> list) {
      for (final b in list) {
        final p = b.p, on = p.name == hit;
        final rad = p.size * scale * b.depth * (on ? 1.4 : 1);
        if (p.ring) {
          canvas.drawOval(Rect.fromLTWH(b.pos.dx - rad * 2, b.pos.dy - rad * 0.7, rad * 4, rad * 1.4),
              Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8 * scale..color = p.color.withValues(alpha: 0.75));
        }
        _sphere(canvas, b.pos, rad, p.color);
        if (p.ring) {
          final arc = Path();
          for (var i = 0; i <= 24; i++) {
            final q = i / 24 * math.pi;
            final pt = Offset(b.pos.dx + rad * 2 * math.cos(q), b.pos.dy + rad * 0.7 * math.sin(q));
            i == 0 ? arc.moveTo(pt.dx, pt.dy) : arc.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(arc, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8 * scale..color = p.color.withValues(alpha: 0.9));
        }
        if (p.name == 'Earth') _sphere(canvas, _pt(t * 3.2, rad * 2.4, b.pos), rad * 0.32, const Color(0xFFD6E4FF));
        if (on) {
          final tp = TextPainter(text: TextSpan(text: p.name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)), textDirection: TextDirection.ltr)..layout();
          tp.paint(canvas, Offset(b.pos.dx - tp.width / 2, b.pos.dy - rad - 24));
        }
      }
    }

    final far = bodies.where((b) => b.pos.dy < c.dy).toList()..sort((a, b) => a.pos.dy.compareTo(b.pos.dy));
    final near = bodies.where((b) => b.pos.dy >= c.dy).toList()..sort((a, b) => a.pos.dy.compareTo(b.pos.dy));
    draw(far);

    // Central star: a blue-white core with a breathing accent-blue corona.
    final sun = r * 0.11, breathe = 1 + 0.12 * math.sin(t * 1.6);
    canvas.drawCircle(
      c, sun * 3.2 * breathe,
      Paint()
        ..shader = RadialGradient(colors: [const Color(0xFF4B94EE).withValues(alpha: 0.5), const Color(0xFF4B94EE).withValues(alpha: 0.12), Colors.transparent], stops: const [0.25, 0.5, 1])
            .createShader(Rect.fromCircle(center: c, radius: sun * 3.2 * breathe)),
    );
    _sphere(canvas, c, sun, const Color(0xFFBFD9FF));
    draw(near);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) => true;
}
