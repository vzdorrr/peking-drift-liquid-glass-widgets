// Shared drag gesture state and handlers for bottom bar tab indicators.
//
// Eliminates duplication between [TabIndicatorState] and
// [SearchableTabIndicatorState]. Both had identical state fields, coordinate
// helpers, and gesture handlers — causing the same bugs (issue #22, #23) to
// exist in two places.
//
// NOT part of the public API — do not export from liquid_glass_widgets.dart.

import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/widgets.dart';

import '../../../utils/draggable_indicator_physics.dart';

/// Shared drag gesture state and handlers for bottom bar indicators.
///
/// Apply to a [State] subclass with `with TabDragGestureMixin<MyWidget>`.
/// Implement the three abstract getters to wire up the mixin.
///
/// Exposes handler methods that map directly to [GestureDetector] callbacks:
/// - [onBarDragDown] → `onHorizontalDragDown`
/// - [onBarDragStart] → `onHorizontalDragStart`
/// - [onBarDragUpdate] → `onHorizontalDragUpdate`
/// - [onBarDragEnd] → `onHorizontalDragEnd`
/// - [onBarDragCancel] → `onHorizontalDragCancel`
/// - [onBarTapDown] → `onTapDown`
mixin TabDragGestureMixin<T extends StatefulWidget> on State<T> {
  // ── Abstract interface ────────────────────────────────────────────────────

  /// Total number of tabs.
  int get tabCount;

  /// Index of the currently selected tab.
  int get tabIndex;

  /// Called once per gesture lifecycle when the active tab should change.
  ///
  /// Always invoked unconditionally — callers may use repeat-tap to trigger
  /// scroll-to-top or refresh on the active tab (issue #22).
  void notifyTabChanged(int index);

  // ── Shared state ──────────────────────────────────────────────────────────

  /// True while the pointer is physically held down.
  ///
  /// Drives jelly thickness animation. Set by [onBarDragDown] and also by
  /// the raw [Listener] in the concrete class's build method.
  bool tabIsDown = false;

  /// True while a horizontal drag gesture is in progress.
  bool tabIsDragging = false;

  /// Bumped to force the interactive [GestureDetector] — and its underlying
  /// framework gesture recognizer — to be torn down and recreated. Used by
  /// [_recoverIfGestureStuck] to clear a recognizer left wedged after a dropped
  /// terminal callback over a PlatformView. Concrete classes must key the
  /// detector on this value.
  int gestureEpoch = 0;

  /// True from [onBarDragDown] until a terminal callback ([onBarDragEnd] or
  /// [onBarDragCancel]) runs. If the raw pointer-up/cancel arrives with this
  /// still set, the terminal callback was dropped (PlatformView gesture-arena
  /// race) and the recognizer is wedged — covers both the `down`-without-cancel
  /// (tap) and `START`-without-end (drag) freeze signatures.
  bool _gestureActive = false;
  final _barPointers = <int>{};
  bool _pointerCancelled = false;
  int _gestureSequence = 0;

  /// Локальный форк: true с момента tap-down (курсор переехал на нажатую вкладку)
  /// до коммита тапа ([onBarTapUp]) или начала drag'а. Если жест отменяется
  /// (onHorizontalDragCancel) и тап так и не закоммитился — курсор возвращается
  /// на текущую вкладку (post-frame, чтобы не конкурировать с приходящим tap-up).
  bool _tapPending = false;

  /// Current horizontal alignment of the indicator in the range [-1, 1].
  double tabXAlign = 0.0;

  /// Lateral sway offset in logical pixels.
  ///
  /// Driven by horizontal drag velocity — gives the bar body a subtle
  /// physical response when the interactive pill is dragged left/right,
  /// mimicking iOS 26 bottom bar behaviour. Animated back to `0.0` via
  /// a spring when the drag ends or is cancelled.
  ///
  /// Maximum magnitude is clamped to [_maxSwayPx].
  double barSwayOffset = 0.0;

  /// Maximum lateral sway in logical pixels — keeps the effect subtle.
  static const double _maxSwayPx = 0.75;

  /// Scale factor mapping instantaneous drag delta to sway offset.
  static const double _swayScale = 0.08;

  /// Minimum drag delta magnitude (px/frame) required to trigger sway.
  /// Below this threshold the bar stays still — only fast flicks cause sway.
  static const double _swayVelocityThreshold = 4.0;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    tabXAlign = computeTabAlignment(tabIndex);
  }

  /// Call from [didUpdateWidget] when tabIndex or tabCount may have changed.
  void updateTabAlignIfNeeded(int oldTabIndex, int oldTabCount) {
    if (oldTabIndex != tabIndex || oldTabCount != tabCount) {
      if (mounted) setState(() => tabXAlign = computeTabAlignment(tabIndex));
    }
  }

  // ── Coordinate helpers ────────────────────────────────────────────────────

  /// Maps a tab index to horizontal alignment in [-1, 1].
  double computeTabAlignment(int index) =>
      DraggableIndicatorPhysics.computeAlignment(index, tabCount);

  /// Maps a global pointer position to alignment in [-1, 1] with rubber-band
  /// resistance applied at the edges.
  double alignmentFromGlobal(Offset globalPosition) =>
      DraggableIndicatorPhysics.getAlignmentFromGlobalPosition(
        globalPosition,
        context,
        tabCount,
      );

  int _tabIndexAt(Offset position) {
    final relativeX = (alignmentFromGlobal(position) + 1) / 2;
    return (relativeX * tabCount).floor().clamp(0, tabCount - 1);
  }

  // ── Gesture handlers ──────────────────────────────────────────────────────

  void onBarPointerDown(PointerDownEvent event) {
    if (!mounted || !_barPointers.add(event.pointer)) return;
    if (_barPointers.length != 1) return;
    _gestureSequence++;
    _pointerCancelled = false;
    if (!tabIsDown) setState(() => tabIsDown = true);
  }

  void onBarPointerUp(PointerUpEvent event) {
    if (!mounted ||
        !_barPointers.remove(event.pointer) ||
        _barPointers.isNotEmpty) return;
    if (!tabIsDragging && tabIsDown) setState(() => tabIsDown = false);
    _recoverIfGestureStuck(event.position, cancelled: false);
  }

  void onBarPointerCancel(PointerCancelEvent event) {
    if (!mounted ||
        !_barPointers.remove(event.pointer) ||
        _barPointers.isNotEmpty) return;
    // An accepted Flutter drag can report onEnd for this event.
    _pointerCancelled = true;
    if (_gestureActive) {
      _recoverIfGestureStuck(event.position, cancelled: true);
    } else if (tabIsDown || tabIsDragging || _tapPending) {
      _settleGesture(tabIndex);
    }
  }

  /// `onHorizontalDragDown` — marks pointer as pressed for jelly activation.
  void onBarDragDown(DragDownDetails d) {
    if (!mounted) return;
    _gestureActive = true;
    if (!tabIsDown) setState(() => tabIsDown = true);
  }

  /// `onHorizontalDragStart` — drag confirmed; lock position to pointer.
  void onBarDragStart(DragStartDetails d) {
    if (!mounted) return;
    _tapPending = false; // начался drag — это не тап
    setState(() {
      tabIsDragging = true;
      tabXAlign = alignmentFromGlobal(d.globalPosition);
    });
  }

  /// `onHorizontalDragUpdate` — track pointer during drag.
  ///
  /// Also updates [barSwayOffset] based on instantaneous drag velocity,
  /// giving the bar a subtle lateral sway when the interactive pill is
  /// flicked quickly — mimicking iOS 26 bottom bar physics.
  ///
  /// Slow drags (below [_swayVelocityThreshold]) produce zero sway;
  /// only fast flicks cause the bar to shift.
  void onBarDragUpdate(DragUpdateDetails d) {
    if (!mounted) return;
    setState(() {
      tabIsDragging = true;
      tabXAlign = alignmentFromGlobal(d.globalPosition);
      // Velocity-gated lateral sway: only fast flicks cause movement.
      if (d.delta.dx.abs() > _swayVelocityThreshold) {
        barSwayOffset =
            (d.delta.dx * _swayScale).clamp(-_maxSwayPx, _maxSwayPx);
      } else {
        barSwayOffset = 0.0;
      }
    });
  }

  /// Applies a drag-resolution state change safely.
  ///
  /// [onBarDragEnd]/[onBarDragCancel] can be invoked synchronously while the
  /// element tree is locked — specifically when the indicator's
  /// [RawGestureDetector] is disposed mid-gesture as its subtree is torn down
  /// during a rebuild (the press-hold freeze observed at non-premium quality,
  /// where the fallback render path reparents the interactive subtree). In that
  /// window the [State] is still `mounted` but `setState()` is illegal, so
  /// calling it throws, the cancel cleanup aborts, and the drag state is left
  /// stuck (the bar freezes). Defer to the next frame when invoked during the
  /// build/finalize phase; a genuinely disposing State no-ops via `mounted`.
  void _applyDragResolution(VoidCallback body) {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) body();
      });
    } else {
      body();
    }
  }

  /// `onHorizontalDragEnd` — snap to target tab with velocity fling support.
  ///
  /// Uses the alignment-coordinate inverse formula (issue #23 fix):
  ///   `computeAlignment(i, n)` → `-1 + 2i/(n-1)`
  ///   inverse: `i = ((tabXAlign + 1) / 2) * (n - 1)`
  ///
  /// This corrects the coordinate-space mismatch that caused off-by-one
  /// snapping when the old `relX / (1/tabCount)` formula was used.
  /// Velocity fling is layered on top so a fast swipe carries the indicator
  /// past the nearest-position tab.
  void onBarDragEnd(DragEndDetails d) {
    if (!mounted || !_gestureActive) return;
    if (_pointerCancelled) {
      _settleGesture(tabIndex);
      return;
    }
    final relX = (tabXAlign + 1) / 2;
    final positionIndex =
        (relX * (tabCount - 1)).round().clamp(0, tabCount - 1);

    final box = context.findRenderObject()! as RenderBox;
    final rawVelX = d.velocity.pixelsPerSecond.dx / box.size.width;
    const velocityThreshold = 0.5;
    int target = positionIndex;
    if (rawVelX > velocityThreshold && positionIndex < tabCount - 1) {
      target = positionIndex + 1;
    } else if (rawVelX < -velocityThreshold && positionIndex > 0) {
      target = positionIndex - 1;
    }

    _settleGesture(target, commit: true);
  }

  /// `onHorizontalDragCancel` rolls back the indicator to the current tab.
  void onBarDragCancel() {
    if (!_gestureActive && !_tapPending) return;
    if (tabIsDragging || _pointerCancelled) {
      _settleGesture(tabIndex);
      return;
    }

    _gestureActive = false;
    final sequence = _gestureSequence;
    // The recognizer also cancels when a tap wins the arena. Give tap-up
    // this frame to commit before rolling back an uncommitted preview.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && sequence == _gestureSequence && _tapPending) {
        _settleGesture(tabIndex);
      }
    });
  }

  void _settleGesture(
    int target, {
    bool commit = false,
    bool recreateRecognizer = false,
  }) {
    _gestureActive = false;
    _tapPending = false;
    final sequence = _gestureSequence;
    _applyDragResolution(() {
      if (sequence != _gestureSequence) return;
      setState(() {
        tabIsDragging = false;
        tabIsDown = false;
        tabXAlign = computeTabAlignment(target);
        barSwayOffset = 0.0;
        if (recreateRecognizer) gestureEpoch++;
      });
      if (commit) notifyTabChanged(target);
    });
  }

  /// `onTapDown` — marks the bar pressed (jelly visible) but does NOT switch
  /// the tab yet.
  ///
  /// Локальный форк (pazhar_calendar): переключение ЭКРАНА перенесено на tap-UP
  /// ([onBarTapUp]). Иначе нажатие-и-протягивание курсора к другой вкладке
  /// сначала мгновенно прыгало на точку нажатия (tap-down), а потом ещё на цель
  /// drag'а. При этом сам КУРСОР-индикатор переезжает на нажатую вкладку сразу
  /// (на tap-down) — экран же переключится только при отпускании ([onBarTapUp])
  /// или при отпускании после drag'а ([onBarDragEnd]).
  void onBarTapDown(TapDownDetails d) {
    if (!mounted) return;
    final index = _tabIndexAt(d.globalPosition);
    _tapPending = true;
    setState(() {
      tabIsDown = true;
      tabXAlign =
          computeTabAlignment(index); // курсор сразу едет на нажатую вкладку
    });
  }

  /// `onTapUp` — настоящий тап (recognizer drag'а не выиграл арену жестов):
  /// переключаем на вкладку под точкой отпускания. Повторный тап по активной
  /// вкладке по-прежнему пробрасывается (для scroll-to-top / refresh, issue #22).
  void onBarTapUp(TapUpDetails d) {
    if (_pointerCancelled) {
      _settleGesture(tabIndex);
      return;
    }
    _settleGesture(_tabIndexAt(d.globalPosition), commit: true);
  }

  /// If a PlatformView swallows the recognizer's terminal callback, re-create
  /// the recognizer after the raw event. Pointer-up commits at the lift point.
  /// Pointer cancellation restores the caller's selection.
  void _recoverIfGestureStuck(Offset position, {required bool cancelled}) {
    if (!_gestureActive) return;
    final sequence = _gestureSequence;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || sequence != _gestureSequence || !_gestureActive) return;
      _settleGesture(
        cancelled ? tabIndex : _tabIndexAt(position),
        commit: !cancelled,
        recreateRecognizer: true,
      );
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }
}
