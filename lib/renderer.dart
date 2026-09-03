/// Advanced Liquid Glass renderer primitives.
///
/// This is a supported public entry point for applications that need the raw
/// renderer. Most applications should import `liquid_glass_widgets.dart` and
/// prefer [AdaptiveGlass] or the higher-level `Glass*` widgets.
///
/// `LiquidGlass` uses the Impeller renderer directly. It can render no glass
/// effect on Skia or web; use the adaptive widget layer for cross-platform UI.
library;

export 'src/renderer/liquid_glass_renderer.dart';
