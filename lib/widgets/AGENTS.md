# Public Flutter widgets

Start at [liquid_glass_widgets.dart](../liquid_glass_widgets.dart) for supported exports. [adaptive_glass.dart](shared/adaptive_glass.dart) selects the rendering path. Inputs live in [input](input/), controls in [interactive](interactive/), and navigation bars in [surfaces](surfaces/).

A widget owns its internal controllers and detaches listeners from replaced external controllers. Disabled controls preserve the caller’s value. [GlassSlider](interactive/glass_slider.dart) ends a drag with its last selected value. Disabling it cancels the current drag and releases gesture handling. From the package root run `flutter test test/public_api_test.dart test/adaptive_glass_test.dart`.

In fixed and scrollable [GlassSegmentedControl](interactive/glass_segmented_control.dart), taps and completed drags select enabled segments. Cancelling a drag or releasing over a disabled target returns the indicator to the caller’s current selection.

Both [GlassTabBar](surfaces/glass_tab_bar.dart) variants commit taps and completed drags. Pointer cancellation restores the current selection. The raw pointer listener recovers a recognizer that missed its terminal callback over a PlatformView. Run `flutter test test/tab_bar_gestures_test.dart` to check both terminal paths and the next gesture.

`GlassPicker.showSheet` returns the highlighted value on confirmation and null on dismissal or an empty list. Pass `confirmLabel` to localize the action.
