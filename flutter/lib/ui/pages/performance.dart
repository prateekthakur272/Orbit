import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/core/format.dart';
import 'package:orbit_flutter/src/rust/api/system.dart' as sys;
import 'package:orbit_flutter/ui/common.dart';

class PerformanceView extends StatefulWidget {
  const PerformanceView({super.key});
  @override
  State<PerformanceView> createState() => _PerformanceViewState();
}

class _PerformanceViewState extends State<PerformanceView> {
  sys.MemorySnapshot? mem;
  sys.SystemSnapshot? snap;
  bool loaded = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    final m = await sys.memorySnapshot();
    final s = await sys.systemSnapshot();
    if (!mounted) return;
    setState(() { mem = m; snap = s; loaded = true; });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final m = mem;
    final s = snap;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const PageHeader(title: 'Performance', subtitle: 'Live, read-only readings of memory, load and system state', icon: Icons.speed),
          const SizedBox(height: 8),
          Text("These are measurements only. Orbit doesn't “free memory” or “boost” anything: macOS manages memory itself, and tools claiming otherwise generally don't help.",
              style: TextStyle(fontSize: 12, color: t.colorScheme.onSurfaceVariant)),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: !loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.all(20), children: [
                if (m != null) _memoryCard(context, m) else Text('Memory statistics are unavailable.', style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 16),
                if (s != null) _systemCard(context, s),
              ]),
      ),
    ]);
  }

  Widget _memoryCard(BuildContext context, sys.MemorySnapshot m) {
    final slices = [('Wired', m.wired, Colors.red), ('Active', m.active, Colors.orange), ('Inactive', m.inactive, Colors.yellow), ('Compressed', m.compressed, Colors.purple), ('Free', m.free, Colors.green)];
    final total = slices.fold<int>(0, (a, s) => a + s.$2);
    return CardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Memory · ${fmtBytes(m.total)} installed', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Row(children: [
          SizedBox(width: 160, height: 160, child: CustomPaint(painter: _DonutPainter([for (final s in slices) (s.$2.toDouble(), s.$3)], total.toDouble()))),
          const SizedBox(width: 24),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Column(children: [
                for (final s in slices)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [Icon(Icons.circle, size: 8, color: s.$3), const SizedBox(width: 8), Text(s.$1), const Spacer(), Text(fmtBytes(s.$2))]),
                  ),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Text('Inactive memory is cached data macOS reclaims when needed; it isn\'t a problem.', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
    );
  }

  Widget _systemCard(BuildContext context, sys.SystemSnapshot s) {
    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [Text(k, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), const Spacer(), Text(v)]),
        );
    return CardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('System', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),
        row('CPU cores', '${s.cpuCores} physical, ${s.cpuLogical} logical'),
        row('Load average (1 / 5 / 15 min)', s.load.length == 3 ? s.load.map((l) => l.toStringAsFixed(2)).join(' / ') : 'Unavailable'),
        row('Uptime', fmtDuration(s.uptimeSecs)),
        row('Thermal state', s.thermal),
        row('Low Power Mode', s.lowPower == null ? 'Unavailable' : (s.lowPower! ? 'On' : 'Off')),
      ]),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.total);
  final List<(double, Color)> slices;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 14);
    var start = -3.14159265 / 2;
    for (final s in slices) {
      final sweep = total == 0 ? 0.0 : s.$1 / total * 6.2831853;
      canvas.drawArc(rect, start, sweep, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 28..color = s.$2);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
}
