# Changelog

All notable changes to this project are documented here. The project follows
[Semantic Versioning](https://semver.org).

## [1.0.0] - 2026-12-24

First public release.

### Added

- `ShimmerReveal`: a placeholder whose outline draws itself on at a constant
  pen speed, then shimmers until it is removed. Optional detail on the
  surface, a `tracingComplete` binding, and `isShimmerEnabled` to keep only
  the outline once data has arrived.
- `ShimmerRevealGroup`: shows a placeholder until the data has loaded and every
  placeholder inside it has finished tracing, then cross-fades to the content.
- `shimmerReveal(isLoading:cornerRadius:animation:)`: a modifier that covers any
  view with a placeholder of the same size while it loads.
- `ShimmerRevealStyle` with `.dark` and `.light` presets, applied through the
  environment with `shimmerRevealStyle(_:)`, `shimmerRevealStyle(light:dark:)`
  and `transformShimmerRevealStyle(_:)`. Placeholders follow the color scheme
  by default.
- Reduce Motion support, DocC documentation and a demo app.
