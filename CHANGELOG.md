# Changelog

## 0.19.5+peking.1 - 2026-09-03

- Extracted the byte-identical tracked Peking Drift package baseline into a
  standalone public repository.
- Added `package:liquid_glass_widgets/renderer.dart` as the supported public
  entry point for low-level renderer consumers that previously required
  implementation imports from `src/`.
- Added package provenance, usage guidance, a consumer example, public API
  checks, shader compilation smoke tests, package validation, and GitHub CI.
- Preserved the upstream MIT license and the vendored renderer attribution and
  local-patch record.

The runtime implementation and shader baseline is the Peking Drift tracked copy
derived from `sdegenaar/liquid_glass_widgets` `0.19.5` at commit
`0eb0b1e671ff639eaaf40a88025a66a15345f7e3`, including the renderer patches
already recorded in `lib/src/renderer/RENDERER_ATTRIBUTION.md`.
