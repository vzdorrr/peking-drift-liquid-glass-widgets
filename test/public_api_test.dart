import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as widgets;
import 'package:liquid_glass_widgets/renderer.dart' as renderer;
import 'package:liquid_glass_widgets/widgets/shared/animated_glass_indicator.dart';

void main() {
  for (final scrollable in [false, true]) {
    testWidgets(
        'segment gestures respect selection and enabled state ($scrollable)',
        (tester) async {
      const segments = [
        widgets.GlassSegment(label: 'One'),
        widgets.GlassSegment(label: 'Two', enabled: false),
        widgets.GlassSegment(label: 'Three'),
        widgets.GlassSegment(label: 'Four'),
        widgets.GlassSegment(label: 'Five'),
      ];
      var selected = 0;
      var hostBuilds = 0;
      final events = <int>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(builder: (context) {
            hostBuilds++;
            return Center(
              child: SizedBox(
                width: 300,
                child: StatefulBuilder(builder: (context, setState) {
                  void select(int index) {
                    events.add(index);
                    setState(() => selected = index);
                  }

                  return scrollable
                      ? widgets.GlassSegmentedControl.scrollable(
                          segments: segments,
                          selectedIndex: selected,
                          onSegmentSelected: select,
                          quality: widgets.GlassQuality.minimal,
                        )
                      : widgets.GlassSegmentedControl(
                          segments: segments,
                          selectedIndex: selected,
                          onSegmentSelected: select,
                          quality: widgets.GlassQuality.minimal,
                        );
                }),
              ),
            );
          }),
        ),
      ));
      await tester.pumpAndSettle();
      final baselineBuilds = hostBuilds;
      (double, double?) indicator() {
        final pill = tester
            .widgetList<AnimatedGlassIndicator>(
              find.byType(AnimatedGlassIndicator),
            )
            .firstWhere((indicator) => indicator.paintBackground);
        return (pill.exactOffset ?? pill.alignment.x, pill.exactWidth);
      }

      final initial = indicator();
      final first = tester.getCenter(find.text('One'));
      final disabled = tester.getCenter(find.text('Two'));
      final active = tester.getCenter(find.text('Three'));
      Future<void> dragTo(Offset target, {bool cancel = false}) async {
        final gesture = await tester.startGesture(first);
        await tester.pump();
        await gesture.moveBy(const Offset(22, 0),
            timeStamp: const Duration(milliseconds: 100));
        await gesture.moveTo(target,
            timeStamp: const Duration(milliseconds: 450));
        await tester.pumpAndSettle();
        expect(indicator().$1, isNot(closeTo(initial.$1, .1)));
        if (cancel) {
          await gesture.cancel();
        } else {
          await gesture.up(timeStamp: const Duration(milliseconds: 850));
        }
        await tester.pumpAndSettle();
      }

      void expectInitial() {
        expect(events, isEmpty);
        expect(indicator().$1, closeTo(initial.$1, .01));
        if (initial.$2 case final width?) {
          expect(indicator().$2, closeTo(width, .01));
        }
      }

      await tester.tapAt(disabled);
      await tester.pumpAndSettle();
      expectInitial();
      await dragTo(disabled);
      expectInitial();
      await dragTo(disabled, cancel: true);
      expectInitial();
      await dragTo(active, cancel: true);
      expectInitial();
      await dragTo(active);
      expect(events, [2]);
      expect(indicator().$1, greaterThan(initial.$1 + .5));
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(events, [2, 0]);
      expect(indicator().$1, closeTo(initial.$1, .01));
      expect(hostBuilds, baselineBuilds);
    });
  }

  testWidgets(
      'picker confirms the selected or initial item and supports cancellation',
      (tester) async {
    String? result;
    var choices = ['A', 'B', 'C'];
    await tester.pumpWidget(CupertinoApp(
        home: Builder(
            builder: (context) => CupertinoButton(
                child: const Text('Open'),
                onPressed: () async {
                  result = await widgets.GlassPicker.showSheet(
                      context: context,
                      items: choices,
                      itemBuilder: (v) => Center(child: Text(v)));
                }))));
    Future<void> open() async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    await open();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, 'A');
    await open();
    final wheel =
        tester.widget<ListWheelScrollView>(find.byType(ListWheelScrollView));
    (wheel.controller as FixedExtentScrollController).jumpToItem(1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, 'B');
    await open();
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(result, isNull);
    choices = [];
    await open();
    expect(find.byType(CupertinoPicker), findsNothing);
    expect(result, isNull);
  });

  testWidgets('disabled search actions preserve the external value',
      (tester) async {
    final controller = TextEditingController(text: 'China');
    final changes = <String>[];
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: widgets.GlassSearchBar(
      controller: controller,
      enabled: false,
      onChanged: changes.add,
      quality: widgets.GlassQuality.minimal,
    ))));
    await tester.tap(find.byKey(const ValueKey('clear')));
    await tester.pumpAndSettle();
    expect(controller.text, 'China');
    expect(changes, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('discrete slider measures divisions from its lower bound',
      (tester) async {
    for (final min in [10.0, -20.0]) {
      final events = <double>[];
      final completed = <double>[];
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Center(
                  child: SizedBox(
        width: 300,
        child: widgets.GlassSlider(
            min: min,
            max: min + 10,
            divisions: 5,
            value: min,
            quality: widgets.GlassQuality.minimal,
            onChanged: events.add,
            onChangeEnd: completed.add),
      )))));
      final box = tester.getRect(find.byType(widgets.GlassSlider));
      final drag = await tester.startGesture(box.center);
      await drag.moveTo(Offset(box.left + 15, box.center.dy));
      await tester.pump();
      await drag.moveTo(Offset(box.left + 14, box.center.dy));
      await tester.pump();
      expect(events.last, min);
      await drag.moveTo(Offset(box.left + 15 + 270 * 0.4, box.center.dy));
      await tester.pump();
      expect(events.last, min + 4);
      await drag.moveTo(Offset(box.right - 15, box.center.dy));
      await drag.up();
      await tester.pumpAndSettle();
      expect(events.last, min + 10);
      expect(completed, [min + 10]);
    }
  });

  testWidgets('slider ends with the emitted value before the parent commits',
      (tester) async {
    final starts = <double>[];
    final changes = <double>[];
    final ends = <double>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: widgets.GlassSlider(
              value: 0,
              onChangeStart: starts.add,
              onChanged: changes.add,
              onChangeEnd: ends.add,
              quality: widgets.GlassQuality.minimal,
            ),
          ),
        ),
      ),
    ));
    final slider = find.byType(widgets.GlassSlider);
    final box = tester.getRect(slider);
    final drag = await tester.startGesture(box.center);
    await drag.moveBy(const Offset(48, 0));
    await drag.moveTo(Offset(box.right - 15, box.center.dy));
    await drag.up();
    await tester.pumpAndSettle();

    expect(starts, [0]);
    expect(changes.last, 1);
    expect(ends, [1]);
    expect(tester.widget<widgets.GlassSlider>(slider).value, 0);
  });

  testWidgets('disabling the slider cancels input and leaves parent gestures',
      (tester) async {
    final starts = <double>[];
    final changes = <double>[];
    final ends = <double>[];
    var parentDrags = 0;
    Widget screen({required bool enabled}) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: GestureDetector(
                  onHorizontalDragStart: (_) => parentDrags++,
                  child: widgets.GlassSlider(
                    label: 'Volume',
                    value: 0.25,
                    onChangeStart: starts.add,
                    onChanged: enabled ? changes.add : null,
                    onChangeEnd: ends.add,
                    quality: widgets.GlassQuality.minimal,
                  ),
                ),
              ),
            ),
          ),
        );
    final slider = find.byType(widgets.GlassSlider);
    final semantics = find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Volume');

    await tester.pumpWidget(screen(enabled: false));
    await tester.drag(slider, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(starts, isEmpty);
    expect(changes, isEmpty);
    expect(ends, isEmpty);
    expect(parentDrags, 1);
    final disabled = tester.widget<Semantics>(semantics).properties;
    expect(disabled.value, '25%');
    expect(disabled.enabled, isFalse);
    expect(disabled.onIncrease, isNull);
    expect(disabled.onDecrease, isNull);

    await tester.pumpWidget(screen(enabled: true));
    final drag = await tester.startGesture(tester.getCenter(slider));
    await drag.moveBy(const Offset(48, 0));
    await drag.moveBy(const Offset(32, 0));
    await tester.pump();
    expect(starts, [0.25]);
    expect(changes, isNotEmpty);
    expect(tester.widget<Semantics>(semantics).properties.value, isNot('25%'));
    final beforeDisable = List<double>.of(changes);
    await tester.pumpWidget(screen(enabled: false));
    await drag.moveBy(const Offset(30, 0));
    await drag.up();
    await tester.pumpAndSettle();
    expect(tester.widget<Semantics>(semantics).properties.value, '25%');
    expect(changes, beforeDisable);
    expect(ends, isEmpty);

    await tester.drag(slider, const Offset(-90, 0));
    await tester.pumpAndSettle();
    expect(starts, [0.25]);
    expect(ends, isEmpty);
    expect(parentDrags, 2);
  });

  testWidgets('standalone search replaces its text and focus bindings',
      (tester) async {
    final first = TextEditingController(text: 'First query');
    final second = TextEditingController();
    final firstFocus = FocusNode();
    final secondFocus = FocusNode();
    addTearDown(() {
      first.dispose();
      second.dispose();
      firstFocus.dispose();
      secondFocus.dispose();
    });

    Widget screen(TextEditingController? controller, FocusNode? focusNode) =>
        MaterialApp(
          home: Scaffold(
            body: widgets.GlassSearchBar(
              controller: controller,
              focusNode: focusNode,
              showsCancelButton: true,
              quality: widgets.GlassQuality.minimal,
            ),
          ),
        );

    final search = find.byType(EditableText);
    await tester.pumpWidget(screen(first, firstFocus));
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(firstFocus.hasFocus, isTrue);
    expect(find.byKey(const ValueKey('clear')), findsOneWidget);

    await tester.pumpWidget(screen(second, secondFocus));
    await tester.pumpAndSettle();
    var field = tester.widget<EditableText>(search);
    expect(field.controller, same(second));
    expect(field.focusNode, same(secondFocus));
    expect(secondFocus.hasFocus, isTrue);
    expect(find.byKey(const ValueKey('clear')), findsNothing);
    first.text = 'Still owned by the caller';
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('clear')), findsNothing);

    await tester.enterText(search, 'Second query');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('clear')), findsOneWidget);
    await tester.pumpWidget(screen(null, null));
    await tester.pumpAndSettle();
    field = tester.widget<EditableText>(search);
    expect(field.controller.text, 'Second query');
    expect(field.focusNode.hasFocus, isTrue);
    expect(secondFocus.hasFocus, isFalse);

    await tester.pumpWidget(screen(first, firstFocus));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(search).controller, same(first));
    expect(firstFocus.hasFocus, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('searchable tab bar uses replacement text and focus controllers',
      (tester) async {
    final first = TextEditingController(text: 'First query');
    final second = TextEditingController(text: 'Second query');
    final firstFocus = FocusNode();
    final secondFocus = FocusNode();
    addTearDown(() {
      first.dispose();
      second.dispose();
      firstFocus.dispose();
      secondFocus.dispose();
    });

    Widget screen(TextEditingController controller, FocusNode focusNode) =>
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: widgets.GlassTabBar.searchable(
              tabs: const [widgets.GlassTab(label: 'Library')],
              selectedIndex: 0,
              onTabSelected: (_) {},
              isSearchActive: true,
              quality: widgets.GlassQuality.minimal,
              searchConfig: widgets.GlassSearchBarConfig(
                onSearchToggle: (_) {},
                controller: controller,
                focusNode: focusNode,
              ),
            ),
          ),
        );
    await tester.pumpWidget(screen(first, firstFocus));
    await tester.pumpAndSettle();
    final search = find.byType(CupertinoTextField);
    expect(tester.widget<CupertinoTextField>(search).controller, same(first));
    await tester.pumpWidget(screen(second, secondFocus));
    await tester.pumpAndSettle();
    final field = tester.widget<CupertinoTextField>(search);
    expect(field.controller, same(second));
    expect(field.focusNode, same(secondFocus));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('recommended widget entry point remains available', () {
    expect(widgets.AdaptiveGlass.new, isA<Function>());
    expect(widgets.LiquidGlassSettings.new, isA<Function>());
    expect(widgets.LiquidRoundedSuperellipse.new, isA<Function>());
  });

  test('Peking Drift renderer compatibility surface is public', () {
    final constructors = <Object>[
      renderer.GlassGlow.new,
      renderer.LiquidGlass.new,
      renderer.LiquidGlassLayer.new,
      renderer.LiquidGlassSettings.new,
      renderer.LiquidOval.new,
      renderer.LiquidRoundedRectangle.new,
      renderer.LiquidRoundedSuperellipse.new,
      renderer.LiquidStretch.new,
    ];

    expect(constructors, everyElement(isA<Function>()));
  });
}
