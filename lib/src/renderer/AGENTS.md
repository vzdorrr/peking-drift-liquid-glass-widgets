# Glass renderer and shaders

[renderer.dart](../../renderer.dart) exports the supported renderer API. [liquid_glass_renderer.dart](liquid_glass_renderer.dart) is its implementation entry. Shader assets are declared in [pubspec.yaml](../../../pubspec.yaml) and live in [shaders](../../../shaders/).

Preserve the adaptive fallback for consumers without Impeller. From the package root run `flutter test test/shader_smoke_test.dart test/adaptive_glass_test.dart`. The [example](../../../example/lib/main.dart) exercises the consumer imports.
