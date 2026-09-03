import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:liquid_glass_widgets/renderer.dart' as renderer;

void main() {
  runApp(LiquidGlassWidgets.wrap(child: const ExampleApp()));
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xffcf3f2f), Color(0xff167c5a)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: AdaptiveGlass(
              shape: const renderer.LiquidRoundedSuperellipse(
                borderRadius: 24,
              ),
              settings: const renderer.LiquidGlassSettings(blur: 8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                child: Text('Peking Drift Liquid Glass'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
