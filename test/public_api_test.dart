import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as widgets;
import 'package:liquid_glass_widgets/renderer.dart' as renderer;

void main() {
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
