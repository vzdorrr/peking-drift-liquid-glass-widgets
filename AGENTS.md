# Liquid Glass Widgets

Public Flutter dependency used by `../../mobile` and `../../admin`; each client
pins the remote Git commit in its pubspec. Editing this checkout does not change
the installed dependency in either client.

| Task | Start here |
| --- | --- |
| Public widgets and adaptive rendering | `lib/liquid_glass_widgets.dart`, `lib/widgets/shared/adaptive_glass.dart` |
| Navigation bars and gestures | `lib/widgets/surfaces/`, `lib/widgets/surfaces/shared/` |
| Low-level renderer and shaders | `lib/renderer.dart`, `lib/src/renderer/`, `shaders/` |
| Theme, quality, accessibility | `lib/theme/`, `lib/utils/`, `lib/types/` |
| Consumer imports and shader packaging | `test/`, `example/lib/main.dart`, `.github/workflows/ci.yml` |

The supported imports are `liquid_glass_widgets.dart` and `renderer.dart`.
`GlassTabBar.searchable` принимает замену внешнего контроллера текста и узла фокуса с переносом подписок.
`GlassSearchBar` поддерживает замену контроллера и узла фокуса, переносит активный фокус и сохраняет значение поля при переходе на внутренний контроллер.
Raw `LiquidGlass` requires Impeller; portable UI uses the adaptive widget layer.
Preserve [LICENSE](LICENSE), [NOTICE](NOTICE), and renderer attribution when
updating upstream code. [README](README.md#development) lists the verification
commands; the formatter's one upstream exception is in `tool/check_format.sh`.
