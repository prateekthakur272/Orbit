import 'package:material_ui/material_ui.dart';
import 'package:orbit_flutter/ui/theme.dart';
import 'package:orbit_flutter/ui/widgets.dart';

class ContextMenuItem {
  const ContextMenuItem({required this.label, this.icon, this.leading, this.shortcut, this.danger = false, this.action});

  /// An empty label draws a divider.
  const ContextMenuItem.divider() : this(label: '');

  final String label;
  final IconData? icon;
  final Widget? leading;
  final String? shortcut;
  final bool danger;
  final VoidCallback? action;

  bool get isDivider => label.isEmpty;
}

/// A compact desktop menu (shared design language with DevSpace): used for right-click menus,
/// "more" buttons and every dropdown picker.
class ContextMenu {
  ContextMenu._();

  /// Shows [items] at a *global* position (e.g. a pointer location or `button.localToGlobal`).
  static Future<void> show(BuildContext context, Offset globalPosition, List<ContextMenuItem> items, {double? minWidth}) async {
    final nav = Navigator.of(context, rootNavigator: true);
    // The interface may be zoomed, so convert to the navigator's own coordinate space.
    final navBox = nav.context.findRenderObject() as RenderBox?;
    final position = navBox != null ? navBox.globalToLocal(globalPosition) : globalPosition;
    final action = await nav.push<VoidCallback>(_MenuRoute(
      position: position, items: items, minWidth: minWidth, pal: context.pal, themes: InheritedTheme.capture(from: context, to: nav.context),
    ));
    action?.call();
  }

  /// Shows [items] just below the widget that owns [context] (a button).
  static Future<void> showBelow(BuildContext context, List<ContextMenuItem> items) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return Future.value();
    final topLeft = box.localToGlobal(Offset.zero);
    final bottomLeft = box.localToGlobal(Offset(0, box.size.height));
    // Width is measured in the (possibly zoomed) local space.
    final scale = (box.localToGlobal(Offset(1, 0)) - topLeft).dx;
    return show(context, bottomLeft + const Offset(0, 4), items, minWidth: box.size.width * (scale == 0 ? 1 : scale) / (scale == 0 ? 1 : scale));
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout(this.position, this.minWidth);
  final Offset position;
  final double? minWidth;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) =>
      BoxConstraints(minWidth: (minWidth ?? 170).clamp(170.0, 280.0), maxWidth: 300, maxHeight: c.maxHeight - 24);

  @override
  Offset getPositionForChild(Size size, Size child) {
    var x = position.dx;
    if (x + child.width > size.width - 10) x = (size.width - child.width - 10).clamp(10.0, double.infinity);
    if (x < 10) x = 10;
    var y = position.dy;
    if (y + child.height > size.height - 10) {
      final above = position.dy - child.height - 8;
      y = above >= 10 ? above : (size.height - child.height - 10).clamp(10.0, double.infinity);
    }
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout old) => old.position != position || old.minWidth != minWidth;
}

class _MenuRoute extends PopupRoute<VoidCallback> {
  _MenuRoute({required this.position, required this.items, required this.minWidth, required this.pal, required this.themes});
  final Offset position;
  final List<ContextMenuItem> items;
  final double? minWidth;
  final Pal pal;
  final CapturedThemes themes;

  @override
  Color? get barrierColor => Colors.transparent;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => 'Dismiss';
  @override
  Duration get transitionDuration => const Duration(milliseconds: 90);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondary) => themes.wrap(
        PalScope(
          pal: pal,
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: CustomSingleChildLayout(delegate: _MenuLayout(position, minWidth), child: _Panel(items: items)),
          ),
        ),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.items});
  final List<ContextMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final gutter = items.any((i) => i.icon != null || i.leading != null);
    return Container(
      decoration: BoxDecoration(
        color: p.panel, borderRadius: BorderRadius.circular(8), border: Border.all(color: p.border.withValues(alpha: 0.9)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: p.dark ? 0.28 : 0.10), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final item in items)
              item.isDivider
                  ? Container(margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4), height: 1, color: p.border.withValues(alpha: 0.6))
                  : _Row(item: item, gutter: gutter, onClick: () => Navigator.of(context).pop(item.action)),
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatefulWidget {
  const _Row({required this.item, required this.gutter, required this.onClick});
  final ContextMenuItem item;
  final bool gutter;
  final VoidCallback onClick;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final p = context.pal;
    final bg = hovered ? (item.danger ? p.err.withValues(alpha: 0.15) : p.hover) : Colors.transparent;
    final iconColor = item.danger ? p.err : (hovered ? p.accent : p.muted);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onClick,
        child: Container(
          height: 28,
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (widget.gutter) ...[
              SizedBox(width: 18, child: item.leading ?? (item.icon != null ? Icon(item.icon, size: 13.5, color: iconColor) : null)),
              const SizedBox(width: 8),
            ],
            Expanded(child: T(item.label, size: 12.5, color: item.danger ? p.err : p.text, maxLines: 1)),
            if (item.shortcut != null) ...[
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(color: p.field, borderRadius: BorderRadius.circular(3)),
                child: MonoText(item.shortcut!, size: 10, color: p.muted),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// A button that opens a [ContextMenu] of choices below it (replaces Material dropdowns).
class PickerButton<V> extends StatelessWidget {
  const PickerButton({super.key, required this.value, required this.options, required this.onChanged, this.icon, this.prefix, this.enabled = true, this.height = 34});
  final V value;
  final List<(V, String)> options;
  final ValueChanged<V> onChanged;
  final IconData? icon;

  /// Shown before the selected label, e.g. "Sort:".
  final String? prefix;
  final bool enabled;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final current = options.firstWhere((o) => o.$1 == value, orElse: () => options.first).$2;
    return Builder(
      builder: (btnContext) => HoverBuilder(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        onTap: !enabled
            ? null
            : () => ContextMenu.showBelow(btnContext, [
                  for (final o in options)
                    ContextMenuItem(
                      label: o.$2,
                      leading: o.$1 == value ? Icon(Icons.check_rounded, size: 14, color: p.accent) : const SizedBox(width: 14),
                      action: () => onChanged(o.$1),
                    ),
                ]),
        builder: (_, h) => Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: h && enabled ? p.hover : p.field, borderRadius: BorderRadius.circular(6),
              border: Border.all(color: h && enabled ? p.accent.withValues(alpha: 0.55) : p.border),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 14, color: p.muted), const SizedBox(width: 6)],
              if (prefix != null) ...[T(prefix!, size: 12.5, color: p.muted), const SizedBox(width: 4)],
              T(current, size: 12.5, weight: FontWeight.w500, maxLines: 1),
              const SizedBox(width: 6),
              Icon(Icons.unfold_more_rounded, size: 14, color: p.muted),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Compact search box: search icon, borderless input, clear button.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.text, required this.onChanged, this.hint = 'Search…', this.width = 240, this.height = 34, this.autofocus = false});
  final String text;
  final ValueChanged<String> onChanged;
  final String hint;
  final double width, height;
  final bool autofocus;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController ctrl = TextEditingController(text: widget.text);
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(SearchField old) {
    super.didUpdateWidget(old);
    if (widget.text != ctrl.text) ctrl.text = widget.text;
  }

  @override
  void dispose() {
    ctrl.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final focused = focus.hasFocus;
    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.only(left: 10, right: 4),
      decoration: BoxDecoration(
        color: p.field, borderRadius: BorderRadius.circular(6),
        border: Border.all(color: focused ? p.accent.withValues(alpha: 0.7) : p.border, width: focused ? 1.3 : 1),
      ),
      child: Row(children: [
        Icon(Icons.search_rounded, size: 15, color: focused ? p.accent : p.muted),
        const SizedBox(width: 8),
        Expanded(
          // The font's ascent sits the text slightly low in a collapsed field; nudge it up and fix the line height
          // so the hint and typed text line up with the search icon.
          child: Transform.translate(
            offset: const Offset(0, -3.7),
            child: TextField(
              controller: ctrl,
              focusNode: focus,
              autofocus: widget.autofocus,
              maxLines: 1,
              cursorHeight: 15,
              cursorColor: p.accent,
              textAlignVertical: TextAlignVertical.center,
              strutStyle: const StrutStyle(forceStrutHeight: true, height: 1.0, leading: 0, fontSize: 12.5),
              style: TextStyle(color: p.text, fontSize: 12.5, height: 1.0),
              decoration: InputDecoration(
                isCollapsed: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                hintText: widget.hint, hintStyle: TextStyle(color: p.muted, fontSize: 12.5, height: 1.0),
              ),
              onChanged: (v) {
                setState(() {});
                widget.onChanged(v);
              },
            ),
          ),
        ),
        if (ctrl.text.isNotEmpty)
          IconBtn(icon: Icons.close_rounded, size: 22, iconSize: 12, tooltip: 'Clear', onClick: () {
            ctrl.clear();
            setState(() {});
            widget.onChanged('');
          }),
      ]),
    );
  }
}
