import 'package:material_ui/material_ui.dart';

/// Semantic colour palette (shared design language with DevSpace).
class Pal {
  const Pal({
    required this.dark, required this.bg, required this.panel, required this.sidebar, required this.field, required this.border,
    required this.text, required this.muted, required this.accent, required this.ok, required this.err, required this.warn,
    required this.hover, required this.selected,
  });

  final bool dark;
  final Color bg, panel, sidebar, field, border, text, muted, accent, ok, err, warn, hover, selected;

  static Pal of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<PalScope>()?.pal ?? DarkPal;
}

extension PalContext on BuildContext {
  Pal get pal => Pal.of(this);
}

// Dark is a charcoal with a slight cool-blue tint, so the icon's blue reads as an accent rather than a wash.
// Light keeps the icon's navy for text.
const DarkPal = Pal(
  dark: true,
  bg: Color(0xFF11151C), panel: Color(0xFF181D26), sidebar: Color(0xFF181D26), field: Color(0xFF131822), border: Color(0xFF283040),
  text: Color(0xFFE6EBF3), muted: Color(0xFF8D9AB1), accent: Color(0xFF4B94EE), ok: Color(0xFF2DD4A7), err: Color(0xFFFF7675),
  warn: Color(0xFFFDCB6E), hover: Color(0xFF212835), selected: Color(0xFF2A3447),
);

const LightPal = Pal(
  dark: false,
  bg: Color(0xFFF1F4F9), panel: Color(0xFFFFFFFF), sidebar: Color(0xFFFFFFFF), field: Color(0xFFFFFFFF), border: Color(0xFFDAE2EE),
  text: Color(0xFF12223E), muted: Color(0xFF5F6F88), accent: Color(0xFF2563C7), ok: Color(0xFF0E9F7E), err: Color(0xFFE05655),
  warn: Color(0xFFD99A2B), hover: Color(0xFFE8EEF7), selected: Color(0xFFD8E4F6),
);

/// InheritedTheme so popups, tooltips and dialogs inherit the active palette.
class PalScope extends InheritedTheme {
  const PalScope({super.key, required this.pal, required super.child});
  final Pal pal;

  @override
  bool updateShouldNotify(PalScope old) => pal != old.pal;

  @override
  Widget wrap(BuildContext context, Widget child) => PalScope(pal: pal, child: child);
}

class OrbitTheme {
  OrbitTheme._();

  static Pal palFor(bool dark) => dark ? DarkPal : LightPal;

  static ThemeData make(bool dark) {
    final p = palFor(dark);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));
    const label = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500);
    const size = WidgetStatePropertyAll(Size(0, 34));
    const pad = WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12));
    final scheme = (dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
      primary: p.accent, onPrimary: Colors.white, surface: p.panel, onSurface: p.text, onSurfaceVariant: p.muted,
      outline: p.border, outlineVariant: p.border, surfaceContainerLow: p.sidebar, surfaceContainer: p.panel,
      surfaceContainerHigh: p.hover, surfaceContainerHighest: p.selected, error: p.err,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.bg,
      colorScheme: scheme,
      canvasColor: p.panel,
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: p.hover,
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: size, padding: pad, shape: WidgetStatePropertyAll(shape), textStyle: const WidgetStatePropertyAll(label),
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.accent.withValues(alpha: 0.35) : p.accent),
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: size, padding: pad, shape: WidgetStatePropertyAll(shape), textStyle: const WidgetStatePropertyAll(label),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.muted.withValues(alpha: 0.5) : p.text),
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.hovered) ? p.hover : Colors.transparent),
          side: WidgetStateProperty.resolveWith((s) => BorderSide(color: s.contains(WidgetState.hovered) ? p.accent.withValues(alpha: 0.55) : p.border)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 30)), padding: pad, shape: WidgetStatePropertyAll(shape),
          textStyle: const WidgetStatePropertyAll(label),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.muted.withValues(alpha: 0.5) : p.accent),
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.hovered) ? p.hover : Colors.transparent),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: ButtonStyle(shape: WidgetStatePropertyAll(shape), foregroundColor: WidgetStatePropertyAll(p.muted))),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(shape), textStyle: const WidgetStatePropertyAll(label), visualDensity: VisualDensity.compact,
          side: WidgetStatePropertyAll(BorderSide(color: p.border)),
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.accent.withValues(alpha: 0.14) : Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.accent : p.text),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: p.muted, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.accent : Colors.transparent),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.accent : p.border),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent, linearTrackColor: p.selected),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true, filled: true, fillColor: p.field,
        hintStyle: TextStyle(color: p.muted, fontSize: 12.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: p.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: p.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: p.accent, width: 1.2)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.panel, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: p.border)),
        titleTextStyle: TextStyle(color: p.text, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.panel, surfaceTintColor: Colors.transparent, textStyle: TextStyle(color: p.text, fontSize: 12.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: p.border)),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(textStyle: TextStyle(color: p.text, fontSize: 12.5)),
      listTileTheme: ListTileThemeData(iconColor: p.muted, textColor: p.text, tileColor: Colors.transparent),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(), collapsedShape: const Border(), iconColor: p.muted, collapsedIconColor: p.muted, textColor: p.text, collapsedTextColor: p.text),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(color: const Color(0xFF2A2D35), borderRadius: BorderRadius.circular(5), border: Border.all(color: p.border, width: 0.5)),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
