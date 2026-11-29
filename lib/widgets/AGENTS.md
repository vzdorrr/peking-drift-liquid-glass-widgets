# Public Flutter widgets

Start at [liquid_glass_widgets.dart](../liquid_glass_widgets.dart) for supported exports. [adaptive_glass.dart](shared/adaptive_glass.dart) selects the rendering path. Inputs live in [input](input/), controls in [interactive](interactive/), and navigation bars in [surfaces](surfaces/).

A widget owns its internal controllers and detaches listeners from replaced external controllers. Disabled controls preserve the caller’s value. [GlassSlider](interactive/glass_slider.dart) ends a drag with its last selected value. Disabling it cancels the current drag and releases gesture handling. From the package root run `flutter test test/public_api_test.dart test/adaptive_glass_test.dart`.
