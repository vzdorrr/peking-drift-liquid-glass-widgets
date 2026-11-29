# Liquid Glass Widgets

Public Flutter package used by the Peking Drift learner and admin apps. Both consumers pin a published Git commit in their pubspec. Local edits take effect in consumers after the revision is updated.

| Task | Start here |
| --- | --- |
| Public controls, navigation, input and accessible rendering | [Widget guide](lib/widgets/AGENTS.md), [public exports](lib/liquid_glass_widgets.dart) |
| Renderer changes, shaders and Impeller | [Renderer guide](lib/src/renderer/AGENTS.md), [supported renderer exports](lib/renderer.dart) |
| Theme, quality and shared types | [theme](lib/theme/), [types](lib/types/), [utils](lib/utils/) |
| Consumer integration | [Example](example/lib/main.dart), [CI](.github/workflows/ci.yml) |

From the package root run `bash tool/check_format.sh`, `flutter analyze --no-fatal-infos` and `flutter test`. The [development guide](README.md#development) covers the example bundle and package validation. Preserve the [license](LICENSE) and [renderer attribution](NOTICE) when updating upstream code.
