import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

const _primaryPointer = 100;
const _secondaryPointer = 101;

void main() {
  for (final searchable in [false, true]) {
    final variant = searchable ? 'searchable bar' : 'bottom bar';
    testWidgets('$variant cancels a drag and handles the next drag and tap',
        (tester) async {
      final bar = await _showBar(tester, searchable: searchable);
      final bodyBuilds = bar.bodyBuilds;
      final initialKey = bar.detectorWidget.key;
      final drag = await bar.dragAcross(to: 2);
      expect(bar.selections, isEmpty);
      expect(bar.alignment, greaterThan(0));

      await drag.cancel();
      await tester.pumpAndSettle();
      expect(bar.selections, isEmpty);
      expect(bar.alignment, -1);
      expect(bar.detectorWidget.key, initialKey);
      expect(bar.bodyBuilds, bodyBuilds);

      final press = await tester.startGesture(bar.tab(2));
      await tester.pump(const Duration(milliseconds: 150));
      expect(bar.alignment, 1);
      await press.cancel();
      await tester.pumpAndSettle();
      expect(bar.selections, isEmpty);
      expect(bar.alignment, -1);

      final nextDrag = await bar.dragAcross(to: 2);
      await nextDrag.up();
      await tester.pumpAndSettle();
      expect(bar.selections, [2]);
      expect(bar.alignment, 1);

      await tester.tapAt(bar.tab(1));
      await tester.pumpAndSettle();
      await tester.tapAt(bar.tab(1));
      await tester.pumpAndSettle();
      expect(bar.selections, [2, 1, 1]);
      expect(bar.alignment, 0);
      expect(bar.bodyBuilds, bodyBuilds);
    });

    testWidgets('$variant recovers a missing terminal callback',
        (tester) async {
      final bar = await _showBar(tester, searchable: searchable);
      final bodyBuilds = bar.bodyBuilds;
      final initialKey = bar.detectorWidget.key;
      final drag = await bar.dragAcross(to: 2);

      // Send only the raw event to model a PlatformView swallowing the
      // gesture recognizer's terminal callback.
      bar.listener.onPointerCancel!(
        PointerCancelEvent(pointer: _primaryPointer, position: bar.tab(2)),
      );
      await tester.pumpAndSettle();
      expect(bar.selections, isEmpty);
      expect(bar.alignment, -1);
      expect(bar.detectorWidget.key, isNot(initialKey));
      expect(bar.bodyBuilds, bodyBuilds);
      await drag.cancel();

      final beforeReleaseKey = bar.detectorWidget.key;
      final next = await bar.dragAcross(to: 1);
      bar.listener.onPointerUp!(
        PointerUpEvent(pointer: _primaryPointer, position: bar.tab(2)),
      );
      await tester.pumpAndSettle();
      expect(bar.selections, [2]);
      expect(bar.alignment, 1);
      expect(bar.detectorWidget.key, isNot(beforeReleaseKey));
      await next.up();

      await tester.tapAt(bar.tab(0));
      await tester.pumpAndSettle();
      expect(bar.selections, [2, 0]);
      expect(bar.alignment, -1);
      expect(bar.bodyBuilds, bodyBuilds);
    });

    for (final cancelSecond in [false, true]) {
      testWidgets(
          '$variant keeps dragging after another touch ends ($cancelSecond)',
          (tester) async {
        final bar = await _showBar(tester, searchable: searchable);
        final primary = await bar.dragAcross(to: 2);
        final originalKey = bar.detectorWidget.key;
        final alignment = bar.alignment;
        final secondary =
            await tester.startGesture(bar.tab(1), pointer: _secondaryPointer);

        if (cancelSecond) {
          await secondary.cancel();
        } else {
          await secondary.up();
        }
        await tester.pumpAndSettle();
        expect(bar.selections, isEmpty);
        expect(bar.alignment, alignment);
        expect(bar.detectorWidget.key, originalKey);

        await primary.moveTo(bar.tab(1));
        await tester.pump();
        expect(bar.alignment, lessThan(alignment));
        await primary.moveTo(bar.tab(2));
        await tester.pump();
        await primary.up();
        await tester.pumpAndSettle();
        expect(bar.selections, [2]);
      });
    }
  }
}

Future<_BarHarness> _showBar(
  WidgetTester tester, {
  required bool searchable,
}) async {
  final bar = _BarHarness(tester);
  const tabs = [
    GlassTab(label: 'Library'),
    GlassTab(label: 'Practice'),
    GlassTab(label: 'Profile'),
  ];
  var selected = 0;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(builder: (context) {
        bar.bodyBuilds++;
        return const SizedBox.expand();
      }),
      bottomNavigationBar: StatefulBuilder(
        builder: (context, setState) {
          void select(int index) {
            bar.selections.add(index);
            if (selected != index) setState(() => selected = index);
          }

          return searchable
              ? GlassTabBar.searchable(
                  tabs: tabs,
                  selectedIndex: selected,
                  onTabSelected: select,
                  searchConfig: GlassSearchBarConfig(onSearchToggle: (_) {}),
                  quality: GlassQuality.minimal,
                )
              : GlassTabBar.bottom(
                  tabs: tabs,
                  selectedIndex: selected,
                  onTabSelected: select,
                  quality: GlassQuality.minimal,
                );
        },
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return bar;
}

class _BarHarness {
  _BarHarness(this.tester);

  final WidgetTester tester;
  final selections = <int>[];
  var bodyBuilds = 0;
  final detector = find.byWidgetPredicate(
    (widget) => widget is GestureDetector && widget.onHorizontalDragEnd != null,
  );

  GestureDetector get detectorWidget => tester.widget(detector);

  Listener get listener {
    final gesture = detectorWidget;
    return tester.widget(find.ancestor(
      of: detector,
      matching: find.byWidgetPredicate(
        (widget) => widget is Listener && identical(widget.child, gesture),
      ),
    ));
  }

  double get alignment => (detectorWidget.child as VelocitySpringBuilder).value;

  Offset tab(int index) {
    final bounds = tester.getRect(detector);
    return Offset(
        bounds.left + (index + 0.5) * bounds.width / 3, bounds.center.dy);
  }

  Future<TestGesture> dragAcross({required int to}) async {
    final gesture = await tester.startGesture(tab(0), pointer: _primaryPointer);
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.moveTo(tab(to));
    await tester.pump();
    return gesture;
  }
}
