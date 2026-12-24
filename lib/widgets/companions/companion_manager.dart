import 'package:flutter/material.dart';

import 'companion_overlay.dart';
import 'focus_companion.dart';
import 'quick_capture_companion.dart';
import 'schedule_companion.dart';
import 'task_companion.dart';

export 'companion_overlay.dart' show CompanionCorner;

enum CompanionType { focus, tasks, schedule, quickCapture }

class CompanionState {
  bool open = false;
  bool pinned = false;
  CompanionCorner corner;
  Offset? position; // free-dragged top-left; null => snapped to [corner]
  CompanionState(this.corner);
}

class CompanionController extends ChangeNotifier {
  final Map<CompanionType, CompanionState> _states = {
    CompanionType.focus: CompanionState(CompanionCorner.bottomRight),
    CompanionType.tasks: CompanionState(CompanionCorner.topRight),
    CompanionType.schedule: CompanionState(CompanionCorner.topLeft),
    CompanionType.quickCapture: CompanionState(CompanionCorner.bottomLeft),
  };
  final List<CompanionType> _zOrder = []; // last = top
  final Map<CompanionType, GlobalKey> _keys = {
    for (final t in CompanionType.values) t: GlobalKey(),
  };
  final Map<CompanionType, Offset> lastPlaced = {};
  GlobalKey keyOf(CompanionType t) => _keys[t]!;

  CompanionState stateOf(CompanionType t) => _states[t]!;
  bool isOpen(CompanionType t) => _states[t]!.open;
  bool isPinned(CompanionType t) => _states[t]!.pinned;
  CompanionCorner cornerOf(CompanionType t) => _states[t]!.corner;
  List<CompanionType> get openCompanions =>
      _zOrder.where((t) => _states[t]!.open).toList();
  bool get anyOpen => _states.values.any((s) => s.open);

  void toggle(CompanionType t) => isOpen(t) ? close(t) : open(t);

  void open(CompanionType t) {
    _states[t]!.open = true;
    bringToFront(t, notify: false);
    notifyListeners();
  }

  void close(CompanionType t) {
    _states[t]!.open = false;
    _zOrder.remove(t);
    notifyListeners();
  }

  void closeAll() {
    for (final s in _states.values) {
      s.open = false;
    }
    _zOrder.clear();
    notifyListeners();
  }

  void togglePin(CompanionType t) {
    _states[t]!.pinned = !_states[t]!.pinned;
    notifyListeners();
  }

  void snapTo(CompanionType t, CompanionCorner c) {
    final s = _states[t]!;
    s.corner = c;
    s.position = null;
    notifyListeners();
  }

  void setPosition(CompanionType t, Offset p) {
    _states[t]!.position = p;
    notifyListeners();
  }

  void bringToFront(CompanionType t, {bool notify = true}) {
    if (_zOrder.isNotEmpty && _zOrder.last == t) return;
    _zOrder.remove(t);
    _zOrder.add(t);
    if (notify) notifyListeners();
  }
}

class _CompanionLayout extends SingleChildLayoutDelegate {
  final CompanionCorner corner;
  final Offset? position;
  final double width;
  final ValueChanged<Offset> onPlaced;
  static const margin = 16.0;
  _CompanionLayout(this.corner, this.position, this.width, this.onPlaced);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints(
      minWidth: 0,
      maxWidth: width.clamp(0, c.maxWidth - margin * 2).toDouble(),
      maxHeight: (c.maxHeight - margin * 2).clamp(0, double.infinity));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final o = _compute(size, child);
    onPlaced(o);
    return o;
  }

  Offset _compute(Size size, Size child) {
    final maxX = (size.width - child.width).clamp(0.0, double.infinity);
    final maxY = (size.height - child.height).clamp(0.0, double.infinity);
    if (position != null) {
      return Offset(position!.dx.clamp(0.0, maxX).toDouble(),
          position!.dy.clamp(0.0, maxY).toDouble());
    }
    final left = corner == CompanionCorner.topLeft ||
        corner == CompanionCorner.bottomLeft;
    final top = corner == CompanionCorner.topLeft ||
        corner == CompanionCorner.topRight;
    return Offset(
      (left ? margin : size.width - child.width - margin)
          .clamp(0.0, maxX)
          .toDouble(),
      (top ? margin : size.height - child.height - margin)
          .clamp(0.0, maxY)
          .toDouble(),
    );
  }

  @override
  bool shouldRelayout(_CompanionLayout old) =>
      old.corner != corner || old.position != position || old.width != width;
}

/// Renders open companions in a Stack over [child] (the app body).
/// Must be placed below the Provider tree and a Navigator.
class CompanionOverlayHost extends StatelessWidget {
  final CompanionController controller;
  final Widget child;
  final void Function(int tabIndex)? onNavigateTab;

  const CompanionOverlayHost({
    super.key,
    required this.controller,
    required this.child,
    this.onNavigateTab,
  });

  static const _widths = {
    CompanionType.focus: 280.0,
    CompanionType.tasks: 330.0,
    CompanionType.schedule: 330.0,
    CompanionType.quickCapture: 330.0,
  };

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(child: child),
      Positioned.fill(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final open = controller.openCompanions;
            return LayoutBuilder(builder: (context, box) {
              return Stack(children: [
                for (final t in open)
                  Positioned.fill(
                    key: ValueKey(t),
                    child: CustomSingleChildLayout(
                      delegate: _CompanionLayout(controller.cornerOf(t),
                          controller.stateOf(t).position, _widths[t]!,
                          (o) => controller.lastPlaced[t] = o),
                      child: _build(context, t, box.biggest),
                    ),
                  ),
              ]);
            });
          },
        ),
      ),
    ]);
  }

  Widget _build(BuildContext context, CompanionType t, Size bounds) {
    final s = controller.stateOf(t);
    final key = controller.keyOf(t);

    void drag(Offset delta) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      final size = box?.size ?? const Size(300, 300);
      final p = controller.lastPlaced[t] ?? s.position ?? Offset.zero;
      final next = p + delta;
      controller.setPosition(
          t,
          Offset(
              next.dx.clamp(0.0, (bounds.width - size.width).clamp(0.0, 1e9)),
              next.dy
                  .clamp(0.0, (bounds.height - size.height).clamp(0.0, 1e9))));
    }

    Widget wrap(
        {required String title,
        required IconData icon,
        String? badge,
        Color? badgeDot,
        VoidCallback? onExpand,
        required Widget body}) {
      return KeyedSubtree(
        key: key,
        child: CompanionCard(
          title: title,
          icon: icon,
          badge: badge,
          badgeDot: badgeDot,
          pinned: s.pinned,
          corner: s.position == null ? s.corner : null,
          onClose: () => controller.close(t),
          onPin: () => controller.togglePin(t),
          onExpand: onExpand,
          onFocus: () => controller.bringToFront(t),
          onDrag: drag,
          onSnap: (c) => controller.snapTo(t, c),
          child: body,
        ),
      );
    }

    void nav(int i) => onNavigateTab?.call(i);

    switch (t) {
      case CompanionType.focus:
        return FocusCompanionCard(
            wrap: wrap, onExpand: () => nav(2));
      case CompanionType.tasks:
        return TaskCompanionCard(wrap: wrap, onExpand: () => nav(1));
      case CompanionType.schedule:
        return ScheduleCompanionCard(wrap: wrap, onOpenTab: nav);
      case CompanionType.quickCapture:
        return QuickCaptureCompanionCard(wrap: wrap);
    }
  }
}

/// Signature of the chrome-wrapping function handed to each companion body.
typedef CompanionWrap = Widget Function({
  required String title,
  required IconData icon,
  String? badge,
  Color? badgeDot,
  VoidCallback? onExpand,
  required Widget body,
});
