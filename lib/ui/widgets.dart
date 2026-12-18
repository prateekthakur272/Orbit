import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/theme.dart';

/// Pointers whose drags may move or resize things. Excludes trackpads so two-finger
/// scrolling never triggers an accidental divider drag.
const Set<PointerDeviceKind> kDragDevices = {
  PointerDeviceKind.mouse, PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.invertedStylus, PointerDeviceKind.unknown,
};

class HoverBuilder extends StatefulWidget {
  const HoverBuilder({super.key, required this.builder, this.cursor = SystemMouseCursors.basic, this.onTap, this.onDoubleTap, this.onSecondaryTap});
  final Widget Function(BuildContext context, bool hovered) builder;
  final MouseCursor cursor;
  final VoidCallback? onTap, onDoubleTap, onSecondaryTap;

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    Widget w = MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: widget.builder(context, hovered),
    );
    if (widget.onTap != null || widget.onDoubleTap != null || widget.onSecondaryTap != null) {
      w = GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onTap, onDoubleTap: widget.onDoubleTap, onSecondaryTap: widget.onSecondaryTap, child: w);
    }
    return w;
  }
}

/// Desktop typography helper.
class T extends StatelessWidget {
  const T(this.text, {super.key, this.size = 13, this.weight, this.color, this.maxLines, this.overflow = TextOverflow.ellipsis, this.align});
  final String text;
  final double size;
  final FontWeight? weight;
  final Color? color;
  final int? maxLines;
  final TextOverflow overflow;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Text(text,
      maxLines: maxLines, overflow: overflow, textAlign: align, softWrap: maxLines == 1 ? false : null,
      style: TextStyle(fontSize: size, fontWeight: weight ?? FontWeight.w400, color: color ?? context.pal.text, decoration: TextDecoration.none));
}

class MonoText extends StatelessWidget {
  const MonoText(this.text, {super.key, this.size = 12, this.color, this.weight});
  final String text;
  final double size;
  final Color? color;
  final FontWeight? weight;

  @override
  Widget build(BuildContext context) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
      style: TextStyle(fontFamily: 'Menlo', fontSize: size, fontWeight: weight, color: color ?? context.pal.text, decoration: TextDecoration.none));
}

class Btn extends StatelessWidget {
  const Btn({super.key, required this.label, this.icon, this.onClick, this.primary = false, this.outlined = false, this.danger = false, this.height = 34, this.fontSize});
  final String label;
  final IconData? icon;
  final VoidCallback? onClick;
  final bool primary, outlined, danger;
  final double height;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final enabled = onClick != null;
    return HoverBuilder(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      onTap: onClick,
      builder: (context, hovered) {
        Color bg, fg;
        Border? border;
        if (primary) {
          bg = danger ? (hovered ? p.err.withValues(alpha: 0.85) : p.err) : (hovered ? p.accent.withValues(alpha: 0.85) : p.accent);
          fg = Colors.white;
        } else if (outlined) {
          bg = hovered ? (danger ? p.err.withValues(alpha: 0.12) : p.hover) : Colors.transparent;
          fg = danger ? p.err : p.text;
          border = Border.all(color: hovered ? (danger ? p.err : p.accent.withValues(alpha: 0.55)) : p.border);
        } else {
          bg = hovered ? p.hover : p.field;
          fg = danger ? p.err : p.text;
          border = Border.all(color: p.border);
        }
        if (!enabled) {
          bg = bg.withValues(alpha: bg.a * 0.5);
          fg = fg.withValues(alpha: 0.5);
        }
        return Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6), border: border),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: height <= 24 ? 13 : 14, color: fg), const SizedBox(width: 6)],
            T(label, size: fontSize ?? (height <= 24 ? 11.5 : 12.5), weight: FontWeight.w500, color: fg),
          ]),
        );
      },
    );
  }
}

class IconBtn extends StatelessWidget {
  const IconBtn({super.key, this.icon, this.iconBuilder, this.onClick, this.tooltip, this.size = 28, this.iconSize = 15, this.color, this.active = false});
  final IconData? icon;

  /// Draws a custom glyph (e.g. the GitHub mark) in the button's current colour instead of [icon].
  final Widget Function(Color color)? iconBuilder;
  final VoidCallback? onClick;
  final String? tooltip;
  final double size, iconSize;
  final Color? color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget btn = HoverBuilder(
      cursor: onClick != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onTap: onClick,
      builder: (context, hovered) {
        final c = color ?? (active ? p.accent : (hovered ? p.text : p.muted));
        final bg = active ? p.accent.withValues(alpha: 0.12) : (hovered ? (p.dark ? const Color(0xFF353942) : const Color(0xFFD6D9DE)) : Colors.transparent);
        return Container(
          width: size, height: size,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
          child: Center(child: iconBuilder != null ? iconBuilder!(c) : Icon(icon, size: iconSize, color: c)),
        );
      },
    );
    if (tooltip != null) btn = Tooltip(message: tooltip!, child: btn);
    return btn;
  }
}

class ClickableNoRipple extends StatelessWidget {
  const ClickableNoRipple({super.key, this.onClick, required this.child});
  final VoidCallback? onClick;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(behavior: HitTestBehavior.opaque, onTap: onClick ?? () {}, child: child);
}

/// Compact toggle: a slim pill track with a small knob that slides.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final enabled = onChanged != null;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            width: 30,
            height: 17,
            padding: const EdgeInsets.all(2),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: value ? p.accent : p.selected,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: value ? p.accent : p.border),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: value ? Colors.white : p.muted,
                shape: BoxShape.circle,
                boxShadow: value ? [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 2, offset: const Offset(0, 1))] : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
