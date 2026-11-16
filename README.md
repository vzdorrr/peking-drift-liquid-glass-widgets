# Peking Drift Liquid Glass Widgets

A maintained Flutter package containing the Liquid Glass widget kit and shader
renderer used by the Peking Drift clients.

This repository starts from
[`sdegenaar/liquid_glass_widgets`](https://github.com/sdegenaar/liquid_glass_widgets)
version `0.19.5`, commit
[`0eb0b1e671ff639eaaf40a88025a66a15345f7e3`](https://github.com/sdegenaar/liquid_glass_widgets/commit/0eb0b1e671ff639eaaf40a88025a66a15345f7e3).
The fork release is `0.19.5+peking.1`. See [NOTICE](NOTICE) for complete
provenance and renderer attribution.

## Installation

Use the Git repository directly and pin a release tag or exact commit in
production:

```yaml
dependencies:
  liquid_glass_widgets:
    git:
      url: https://github.com/vzdorrr/peking-drift-liquid-glass-widgets.git
      ref: v0.19.5+peking.1
```

Then fetch dependencies:

```sh
flutter pub get
```

## Recommended API

Use the main library for adaptive, cross-platform widgets:

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class GlassExample extends StatelessWidget {
  const GlassExample({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveGlass(
      shape: const LiquidRoundedSuperellipse(borderRadius: 20),
      settings: const LiquidGlassSettings(blur: 8),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Hello, glass'),
      ),
    );
  }
}
```

Applications can optionally initialize shader resources before `runApp`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  runApp(LiquidGlassWidgets.wrap(child: const MyApp()));
}
```

## Public renderer entry point

Code that intentionally uses low-level renderer primitives must import the
supported renderer library instead of `src/`:

```dart
import 'package:liquid_glass_widgets/renderer.dart' as renderer;
```

The renderer entry point includes all primitives from the vendored renderer
barrel. In particular, it provides stable public paths for the types used by
the Peking Drift clients: `GlassGlow`, `LiquidGlass`, `LiquidGlassLayer`,
`LiquidGlassSettings`, `LiquidOval`, `LiquidRoundedRectangle`,
`LiquidRoundedSuperellipse`, and `LiquidStretch`.

Prefer `AdaptiveGlass` for production UI across Android, iOS, and web.
`LiquidGlass` is a direct Impeller primitive and is intentionally not exported
from the main widget barrel.

## Platform support

The package declares Android, iOS, Linux, macOS, web, and Windows support.
Rendering quality adapts by backend:

- Impeller can use the full Liquid Glass renderer.
- Skia and web should use the adaptive/lightweight renderer.
- accessibility settings and reduced transparency are supported by the widget
  layer.

## Development

```sh
flutter pub get
bash tool/check_format.sh
flutter analyze --no-fatal-infos
flutter test
flutter pub publish --dry-run

cd example
flutter pub get
flutter build bundle --debug
```

The test suite checks accessible shader fallbacks, live blur over platform views,
grouped settings updates, and compilation of every declared fragment shader.
The example bundle is an additional package-consumer smoke test for public imports
and shader asset packaging. CI currently pins Flutter `3.44.4` for reproducible shader and
formatter output while the package itself supports Flutter `>=3.41.0`.
Analyzer infos remain visible but are not fatal so the byte-identical upstream
baseline does not need source-only churn for dependency deprecation notices.

## License

MIT. The original license is preserved in [LICENSE](LICENSE). Renderer-specific
provenance and local patch notes remain in
[`lib/src/renderer/RENDERER_ATTRIBUTION.md`](lib/src/renderer/RENDERER_ATTRIBUTION.md).
