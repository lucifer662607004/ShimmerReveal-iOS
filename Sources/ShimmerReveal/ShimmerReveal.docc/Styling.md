# Styling

Change colors and timing for one placeholder or a whole screen.

## Overview

Placeholders read a ``ShimmerRevealStyle`` from the environment. With no
style set, they use ``ShimmerRevealStyle/light`` in light mode and
``ShimmerRevealStyle/dark`` in dark mode.

There are three modifiers. Each applies to every placeholder inside the view
you call it on, and the call closest to a placeholder wins.

| Modifier | Use it to |
|---|---|
| ``SwiftUICore/View/shimmerRevealStyle(_:)`` | Use one style, whatever the color scheme. |
| ``SwiftUICore/View/shimmerRevealStyle(light:dark:)`` | Use your own pair of styles for light and dark mode. |
| ``SwiftUICore/View/transformShimmerRevealStyle(_:)`` | Change a few properties and keep everything else, including light/dark switching. |

## Change a few properties

``SwiftUICore/View/transformShimmerRevealStyle(_:)`` is usually what you want.
It changes the style the view would otherwise get, in light and dark mode
alike:

```swift
SkeletonPage()
    // A faster pen for every placeholder on the page.
    .transformShimmerRevealStyle { $0.traceSpeed = 1900 }
```

Calls stack, so you can set something for the page and adjust it further for
one placeholder:

```swift
VStack {
    ShimmerReveal(cornerRadius: 24).frame(height: 220)  // keeps its glow

    ShimmerReveal(cornerRadius: 10)
        .frame(width: 140, height: 20)
        .transformShimmerRevealStyle { $0.glowRadius = 0 }
}
.transformShimmerRevealStyle { $0.traceSpeed = 1900 }
```

## Use a fixed style

When your screen always has a dark background, whatever the system setting,
pin the style:

```swift
SpaceGallery()
    .shimmerRevealStyle(.dark)
```

Or build your own from a preset:

```swift
var brand = ShimmerRevealStyle.dark
brand.traceColor = .cyan
brand.highlightColor = .cyan
brand.highlightOpacity = 0.2
brand.surfaceColor = .cyan.opacity(0.06)

SkeletonPage()
    .shimmerRevealStyle(brand)
```

You can also create a style from scratch. Every value you leave out matches
``ShimmerRevealStyle/dark``:

```swift
let style = ShimmerRevealStyle(traceSpeed: 1200, lineWidth: 1.5, glowRadius: 0)
```

## Tune the timing

How long a trace takes is the length of the placeholder's border divided by
``ShimmerRevealStyle/traceSpeed``, with
``ShimmerRevealStyle/minimumTraceDuration`` as a floor. A 360 × 220 card with a
24-point corner radius has a border of about 1,120 points:

| `traceSpeed` | Trace time |
|---|---|
| 800 (default) | 1.4 s |
| 1200 | 0.9 s |
| 1900 | 0.6 s |

Pick the speed by the biggest placeholder on the screen, since it finishes
last and decides when the content can appear. Small placeholders stay visible
thanks to the floor.

## Keep it fast

The highlight sweep is a single repeating animation per placeholder, run by the
render server, so it costs little even with a page full of placeholders. The
most expensive part is the glow during the trace, which blurs the outline on
every frame. With many placeholders on screen, keep the glow on the largest
one and turn it off on the rest with `glowRadius = 0`.
