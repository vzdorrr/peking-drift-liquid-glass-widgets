import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const shaderAssets = <String>[
    'shaders/lightweight_glass.frag',
    'shaders/interactive_indicator.frag',
    'shaders/liquid_glass_geometry_blended.frag',
    'shaders/liquid_glass_final_render.frag',
  ];

  for (final asset in shaderAssets) {
    testWidgets('compiles $asset', (tester) async {
      final program = await ui.FragmentProgram.fromAsset(asset);
      final shader = program.fragmentShader();

      expect(shader, isA<ui.FragmentShader>());
      shader.dispose();
    });
  }
}
