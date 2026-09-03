import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as widgets;
import 'package:liquid_glass_widgets/renderer.dart' as renderer;

void main() {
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

    expect(constructors, hasLength(8));
    expect(constructors, everyElement(isA<Function>()));
  });
}
