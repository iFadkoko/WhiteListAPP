import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Stitch "Pure Obsidian" palette used by all companions.
class CompColors {
  static const black = Color(0xFF000000);
  static const surfaceLow = Color(0xFF0D0D0F);
  static const surface = Color(0xFF141417);
  static const surfaceHigh = Color(0xFF1D1D21);
  static const surfaceHighest = Color(0xFF27272C);
  static const onSurface = Color(0xFFF5F5F7);
  static const onSurfaceVariant = Color(0xFFA1A1AA);
  static const brand = Color(0xFF6C63FF);
  static const accent = Color(0xFFFFD966);
  static const high = Color(0xFFEF4444);
  static const medium = Color(0xFFFACC15);
  static const low = Color(0xFF22C55E);

  static Color fromHex(String hex, [Color fallback = brand]) {
    var h = hex.replaceAll('#', '').trim();
    if (h.length == 6) h = 'FF$h';
    final v = int.tryParse(h, radix: 16);
    return v == null ? fallback : Color(v);
  }
}

TextStyle compHeadline(double size,
        {Color color = CompColors.onSurface,
        FontWeight weight = FontWeight.w700}) =>
    GoogleFonts.spaceGrotesk(
        fontSize: size,
        color: color,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()]);

TextStyle compBody(double size,
        {Color color = CompColors.onSurface,
        FontWeight weight = FontWeight.w500}) =>
    GoogleFonts.inter(fontSize: size, color: color, fontWeight: weight);

enum CompanionCorner { topLeft, topRight, bottomLeft, bottomRight }

extension CompanionCornerLabel on CompanionCorner {
  String get label => switch (this) {
        CompanionCorner.topLeft => 'TL',
        CompanionCorner.topRight => 'TR',
        CompanionCorner.bottomLeft => 'BL',
        CompanionCorner.bottomRight => 'BR',
      };
}

/// Neutral dark pill with a coloured indicator dot (no same-hue badges).
class CompPill extends StatelessWidget {
  final String label;
  final Color? dot;
  final bool active;
  final Color activeColor;
  final VoidCallback? onTap;
  const CompPill(
      {super.key,
      required this.label,
      this.dot,
      this.active = false,
      this.activeColor = CompColors.high,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = active ? activeColor : CompColors.surfaceHigh;
    final fg = active ? CompColors.black : CompColors.onSurface;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot != null) ...[
            Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                    color: active ? CompColors.black : dot,
                    shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: compBody(11, color: fg, weight: FontWeight.w600))),
        ]),
      ),
    );
  }
}

/// Reusable draggable floating card chrome.
class CompanionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? badge;
  final Color? badgeDot;
  final bool pinned;
  final CompanionCorner? corner;
  final VoidCallback onClose;
  final VoidCallback onPin;
  final VoidCallback? onExpand;
  final VoidCallback? onFocus;
  final ValueChanged<Offset> onDrag;
  final VoidCallback? onDragEnd;
  final ValueChanged<CompanionCorner> onSnap;
  final Widget child;

  const CompanionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.pinned,
    required this.onClose,
    required this.onPin,
    required this.onDrag,
    required this.onSnap,
    required this.child,
    this.badge,
    this.badgeDot,
    this.corner,
    this.onExpand,
    this.onFocus,
    this.onDragEnd,
  });

  Widget _iconBtn(IconData i, String tip, VoidCallback? onTap,
      {bool active = false}) {
    return Tooltip(
      message: tip,
      child: InkResponse(
        onTap: onTap,
        radius: 16,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(i,
              size: 16,
              color: active ? CompColors.accent : CompColors.onSurfaceVariant),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onFocus?.call(),
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: CompColors.black,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Color(0xCC000000),
                  blurRadius: 40,
                  offset: Offset(0, 16)),
              BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 12,
                  offset: Offset(0, 4)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Drag handle bar
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: pinned ? null : (d) => onDrag(d.delta),
              onPanEnd: pinned ? null : (_) => onDragEnd?.call(),
              child: MouseRegion(
                cursor: pinned
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.grab,
                child: Container(
                  color: CompColors.surfaceLow,
                  padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        width: 32,
                        height: 4,
                        decoration: BoxDecoration(
                            color: CompColors.surfaceHighest,
                            borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 4),
                    Row(children: [
                      Icon(icon, size: 16, color: CompColors.brand),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(title,
                              overflow: TextOverflow.ellipsis,
                              style: compHeadline(14))),
                      if (badge != null) ...[
                        CompPill(label: badge!, dot: badgeDot),
                        const SizedBox(width: 4),
                      ],
                      _iconBtn(
                          pinned ? Icons.push_pin : Icons.push_pin_outlined,
                          pinned ? 'Unpin' : 'Pin',
                          onPin,
                          active: pinned),
                      if (onExpand != null)
                        _iconBtn(Icons.open_in_full, 'Open in app', onExpand),
                      _iconBtn(Icons.close, 'Close', onClose),
                    ]),
                  ]),
                ),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: child,
              ),
            ),
            // Corner snap chips
            Container(
              color: CompColors.surfaceLow,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(children: [
                Text('SNAP',
                    style: compBody(10,
                        color: CompColors.onSurfaceVariant,
                        weight: FontWeight.w600)),
                const Spacer(),
                for (final c in CompanionCorner.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: GestureDetector(
                      onTap: () => onSnap(c),
                      child: Container(
                        width: 28,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: corner == c
                                ? CompColors.brand
                                : CompColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(c.label,
                            style: compBody(10,
                                color: corner == c
                                    ? CompColors.black
                                    : CompColors.onSurface,
                                weight: FontWeight.w700)),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Solid primary action button used inside companions.
class CompButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  const CompButton(
      {super.key,
      required this.label,
      this.icon,
      this.onTap,
      this.color = CompColors.brand,
      this.textColor = CompColors.black});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(12)),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: textColor),
                const SizedBox(width: 6)
              ],
              Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: compBody(12,
                          color: textColor, weight: FontWeight.w700))),
            ]),
      ),
    );
  }
}
