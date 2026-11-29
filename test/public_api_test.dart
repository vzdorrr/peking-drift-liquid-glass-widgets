import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as widgets;
import 'package:liquid_glass_widgets/renderer.dart' as renderer;

void main() {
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
