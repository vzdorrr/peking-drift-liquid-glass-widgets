import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:liquid_glass_widgets/renderer.dart' as renderer;

void main() {
  const shape = LiquidRoundedSuperellipse(borderRadius: 20);

  testWidgets('system high contrast bypasses shaders and keeps controls usable',
      (tester) async {
    var taps = 0;

    await tester.pumpWidget(_host(
      highContrast: true,
      child: AdaptiveGlass(
        shape: shape,
        settings: const LiquidGlassSettings(blur: 8, saturation: 1),
        quality: GlassQuality.premium,
        child: TextButton(
          onPressed: () => taps++,
          child: const Text('Open material'),
        ),
      ),
    ));

    expect(find.byType(GlassAccessibilityScope), findsNothing);
    expect(find.byType(LightweightLiquidGlass), findsNothing);
    expect(find.byType(renderer.LiquidGlass), findsNothing);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.bySemanticsLabel('Open material'), findsOneWidget);
    await tester.tap(find.text('Open material'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('interactive glass retains live blur over platform views',
      (tester) async {
    var taps = 0;
    Widget surface({required bool platformViewBackdrop}) => _host(
          child: AdaptiveGlass(
            shape: shape,
            settings: const LiquidGlassSettings(blur: 8, saturation: 1),
            quality: GlassQuality.minimal,
            isInteractive: true,
            platformViewBackdrop: platformViewBackdrop,
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Map control'),
            ),
          ),
        );

    await tester.pumpWidget(surface(platformViewBackdrop: false));
    expect(find.byType(BackdropFilter), findsNothing);
    await tester.tap(find.text('Map control'));

    await tester.pumpWidget(surface(platformViewBackdrop: true));
    expect(find.byType(BackdropFilter), findsOneWidget);
    // Rectangular clipping is forwarded to native PlatformView composition.
    expect(find.byType(ClipRRect), findsWidgets);
    expect(find.byType(LightweightLiquidGlass), findsNothing);
    expect(find.byType(renderer.LiquidGlass), findsNothing);
    await tester.tap(find.text('Map control'));
    expect(taps, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grouped glass follows changes to inherited blur',
      (tester) async {
    final grouped = AdaptiveGlass.grouped(
      shape: shape,
      quality: GlassQuality.minimal,
      child: const SizedBox(width: 100, height: 40, child: Text('Grouped')),
    );
    Widget layer(double blur) => _host(
          child: InheritedLiquidGlass(
            settings: LiquidGlassSettings(blur: blur, saturation: 1),
            child: grouped,
          ),
        );

    await tester.pumpWidget(layer(0));
    expect(find.byType(BackdropFilter), findsNothing);
    await tester.pumpWidget(layer(8));
    expect(find.byType(BackdropFilter), findsOneWidget);
    await tester.pumpWidget(layer(0));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Grouped'), findsOneWidget);
    expect(tester.getSize(find.text('Grouped')), const Size(100, 40));
    expect(tester.takeException(), isNull);
  });
}

Widget _host({required Widget child, bool highContrast = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(highContrast: highContrast),
        child: Scaffold(body: Center(child: child)),
      ),
    );
