<p align="center">
  <img src=".github/assets/spacepaper-loading.gif" width="300" alt="ShimmerReveal in SpacePaper: an outline draws itself around each card, the cards shimmer, then the wallpapers fade in">
</p>

<h1 align="center">ShimmerReveal</h1>

<p align="center">
  A SwiftUI loading placeholder that traces its outline, then shimmers until your content is ready.
</p>

<p align="center">
  <a href="https://github.com/lucifer662607004/ShimmerReveal-iOS/actions/workflows/ci.yml"><img src="https://github.com/lucifer662607004/ShimmerReveal-iOS/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?logo=swift&logoColor=white" alt="Swift 6.0">
  <img src="https://img.shields.io/badge/platforms-iOS%2017%20%7C%20macOS%2014%20%7C%20tvOS%2017%20%7C%20watchOS%2010%20%7C%20visionOS%201-blue" alt="Platforms: iOS 17, macOS 14, tvOS 17, watchOS 10, visionOS 1">
  <a href="https://swift.org/package-manager/"><img src="https://img.shields.io/badge/SPM-compatible-brightgreen" alt="Swift Package Manager compatible"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-black" alt="MIT License"></a>
</p>

<p align="center">
  <b>English</b> · <a href="README.zh-CN.md">简体中文</a>
</p>

## See it in SpacePaper

<p align="center">
  <a href="https://apps.apple.com/gb/app/spacepaper-live-wallpapers/id6819883074"><img src=".github/assets/spacepaper-icon.png" width="96" alt="SpacePaper app icon"></a>
</p>

<p align="center">
  ShimmerReveal was built for <a href="https://apps.apple.com/gb/app/spacepaper-live-wallpapers/id6819883074"><b>SpacePaper: Live Wallpapers</b></a>,<br>
  where it draws the placeholders in the gallery while wallpapers load.<br>
  The recording above is SpacePaper's first launch.
</p>

<p align="center">
  A GIF can't show the smooth frame rate or the soft glow.<br>
  To see the real thing on your iPhone, download SpacePaper. It's free.
</p>

<p align="center">
  <a href="https://apps.apple.com/gb/app/spacepaper-live-wallpapers/id6819883074"><img src="https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg" height="44" alt="Download SpacePaper on the App Store"></a>
</p>

## Contents

- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Quick start](#quick-start)
- [Usage](#usage)
- [How it works](#how-it-works)
- [API reference](#api-reference)
- [Accessibility and performance](#accessibility-and-performance)
- [FAQ](#faq)
- [Demo app](#demo-app)
- [Documentation](#documentation)
- [Apps using ShimmerReveal](#apps-using-shimmerreveal)
- [Contributing](#contributing)
- [License](#license)

## Features

- **A two-phase intro.** The outline draws itself on, then the surface fades in
  and a highlight sweeps across it. Every placeholder moves at the same pen
  speed, so a whole screen reads as one hand drawing it.
- **Never cuts the intro short.** `ShimmerRevealGroup` waits for your data *and*
  every trace before it fades to the content, even on a cache hit.
- **One line on any view.** `.shimmerReveal(isLoading:cornerRadius:)` covers a
  view while it loads, at exactly its size.
- **One modifier styles a whole screen.** Light and dark presets switch with
  the color scheme. Change any color, speed or angle in one place.
- **Cheap.** The sweep is one render-server animation per placeholder, with no
  per-frame body updates.
- **Accessible.** Respects Reduce Motion and stays out of VoiceOver's way.
- **No dependencies.** Pure SwiftUI, on every Apple platform.

## Requirements

| | Minimum |
|---|---|
| iOS / iPadOS | 17 |
| macOS | 14 |
| tvOS | 17 |
| watchOS | 10 |
| visionOS | 1 |
| Swift tools | 6.0 (Xcode 16 or later) |

## Installation

ShimmerReveal is distributed with Swift Package Manager.

### Xcode

1. Choose **File > Add Package Dependencies…**
2. Paste `https://github.com/lucifer662607004/ShimmerReveal-iOS.git` into the search field.
3. Choose **Up to Next Major Version** from `1.0.0`, then click **Add Package**.
4. Add the **ShimmerReveal** library to your app target.

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/lucifer662607004/ShimmerReveal-iOS.git", from: "1.0.0"),
],
targets: [
    .target(
        name: "MyFeature",
        dependencies: [
            .product(name: "ShimmerReveal", package: "ShimmerReveal-iOS"),
        ]
    ),
]
```

## Quick start

To cover one view while it loads, add a modifier:

```swift
import SwiftUI
import ShimmerReveal

ProfileCard(profile: profile ?? .placeholder)
    .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)
```

For a whole screen, lay out the placeholder the way the real content will be
laid out, and wrap both in a `ShimmerRevealGroup`:

```swift
struct FeedScreen: View {
    @State private var items: [Item] = []

    var body: some View {
        ScrollView {
            ShimmerRevealGroup(isLoaded: !items.isEmpty) {
                FeedList(items: items)
            } placeholder: {
                VStack(alignment: .leading, spacing: 24) {
                    ShimmerReveal(cornerRadius: 24).frame(height: 220)
                    ShimmerReveal(cornerRadius: 10).frame(width: 140, height: 20)
                    ForEach(0..<4, id: \.self) { _ in
                        ShimmerReveal(cornerRadius: 18).frame(height: 72)
                    }
                }
            }
            .padding(20)
        }
        .task { items = await loadItems() }
    }
}
```

That's all most screens need. The sections below cover the rest.

## Usage

### Covering any view

`.shimmerReveal(isLoading:cornerRadius:)` works on any SwiftUI view. It hides
the view, draws a placeholder of the same size over it, and fades to the view
once the data has arrived and the trace has finished:

```swift
AsyncAvatar(user: user)
    .frame(width: 56, height: 56)
    .shimmerReveal(isLoading: user == nil, cornerRadius: 28)

Text(user?.name ?? "Placeholder name")
    .shimmerReveal(isLoading: user == nil, cornerRadius: 8)
    .transformShimmerRevealStyle { $0.glowRadius = 0 }   // style modifiers go after it
```

- **The view needs a size while it loads.** Give it sample data or a `frame`.
  An empty `Text` has nothing to trace around.
- **The view exists while it's covered**, so its `task` and `onAppear` run.
- **A view that has already loaded when it appears shows at once**, with no
  intro. Rows that scroll back into a lazy stack don't replay it.
- **The outline is always a rounded rectangle.** Half the height gives you a
  capsule or a circle. Other shapes aren't supported.

Which one to use:

| | `.shimmerReveal(isLoading:cornerRadius:)` | `ShimmerRevealGroup` |
|---|---|---|
| Best for | One view, or a few that load on their own | A whole screen or section |
| Placeholder | One, the size of the view | Any layout you build |
| Real content | Exists from the start, hidden | Created when it's time to show it |
| Already loaded when it appears | Shows at once | Plays the intro first |
| Several placeholders | Each view switches by itself | All switch together |

### Sizing a placeholder

A `ShimmerReveal` fills the space it's offered, so size it with `frame` to
match the content it stands in for:

```swift
ShimmerReveal(cornerRadius: 9)
    .frame(width: 200, height: 18)      // a line of text

ShimmerReveal(cornerRadius: 20)
    .frame(height: 220)                 // a card

ShimmerReveal(cornerRadius: 28)
    .frame(width: 56, height: 56)       // a round avatar
```

### Adding detail to the surface

Pass a view builder to draw detail on the skeleton surface. It fades in with
the surface, and the highlight sweeps over it:

```swift
ShimmerReveal(cornerRadius: 16) {
    HStack(spacing: 14) {
        Circle().fill(.secondary.opacity(0.25)).frame(width: 44, height: 44)
        VStack(alignment: .leading, spacing: 8) {
            Capsule().fill(.secondary.opacity(0.25)).frame(height: 12)
            Capsule().fill(.secondary.opacity(0.25)).frame(width: 120, height: 10)
        }
        Spacer(minLength: 0)
    }
    .padding(.horizontal, 16)
}
.frame(height: 72)
```

### Switching to real content

`ShimmerRevealGroup` shows the placeholder until **both** your data has loaded
**and** every `ShimmerReveal` inside it has finished tracing. Then it
cross-fades to the content:

| Your data arrives… | What happens |
|---|---|
| Instantly (cache hit) | The trace still plays in full. Placeholders keep their outline, skip the shimmer, and fade to the content. |
| During the trace | Same: the content appears as soon as the last trace finishes. |
| After the trace | Placeholders shimmer until the data arrives, then fade out. |
| `isLoaded` goes back to `false` | A fresh placeholder appears and the intro plays again. |

You can change how it cross-fades:

```swift
ShimmerRevealGroup(
    isLoaded: model.isReady,
    alignment: .topLeading,
    transition: .opacity.combined(with: .scale(scale: 0.98)),
    animation: .smooth(duration: 0.6)
) {
    Content()
} placeholder: {
    Skeleton()
}
```

### Switching yourself

For full control, skip the group and use the `tracingComplete` binding. It
turns `true` when that placeholder's trace finishes. The largest placeholder
finishes last, so binding that one is enough:

```swift
@State private var items: [Item] = []
@State private var traced = false

var body: some View {
    Group {
        if !items.isEmpty && traced {
            FeedList(items: items)
        } else {
            ShimmerReveal(
                cornerRadius: 24,
                isShimmerEnabled: items.isEmpty,   // keep only the outline once data is in
                tracingComplete: $traced
            )
            .frame(height: 220)
        }
    }
    .animation(.easeInOut(duration: 0.45), value: traced)
    .animation(.easeInOut(duration: 0.45), value: items.isEmpty)
    .task { items = await loadItems() }
}
```

### Styling

Placeholders use `ShimmerRevealStyle.light` in light mode and `.dark` in dark
mode unless you say otherwise. Each modifier applies to every placeholder in
the view it's called on, and the closest call wins.

```swift
// Change a few properties and keep light/dark switching. Calls stack.
SkeletonPage()
    .transformShimmerRevealStyle { $0.traceSpeed = 1900 }

// One style, whatever the color scheme.
SpaceGallery()
    .shimmerRevealStyle(.dark)

// Your own pair.
SkeletonPage()
    .shimmerRevealStyle(light: .light, dark: brandDark)

// Your own style, starting from a preset.
var brandDark = ShimmerRevealStyle.dark
brandDark.traceColor = .cyan
brandDark.highlightColor = .cyan
brandDark.surfaceColor = .cyan.opacity(0.06)
```

SpacePaper, for example, keeps the glow on its large featured card only and
runs the pen at 1900 points per second, so its whole gallery traces in under a
second.

## How it works

1. **Tracing.** A thin outline, with an optional glow, draws itself around the
   rounded rectangle once. The pen speed is the same for every placeholder, so
   bigger placeholders take longer.
2. **Shimmering.** The outline stays as the border. A translucent surface fades
   in under it, and a diagonal highlight sweeps across until you replace the
   placeholder with real content.

Trace time is the border length divided by `traceSpeed`, but never less than
`minimumTraceDuration`. Choose the speed by your largest placeholder, because
it finishes last. For a 360 × 220 card with 24-point corners:

| `traceSpeed` | Trace time |
|---|---|
| `800` (default) | 1.4 s |
| `1200` | 0.9 s |
| `1900` | 0.6 s |

## API reference

### `ShimmerReveal`

```swift
ShimmerReveal(
    cornerRadius: CGFloat,
    isShimmerEnabled: Bool = true,
    tracingComplete: Binding<Bool> = .constant(false),
    content: () -> Content = { EmptyView() }
)
```

| Parameter | Description |
|---|---|
| `cornerRadius` | Corner radius of the outline and the surface. Use half the side for a circle. |
| `isShimmerEnabled` | Whether to fade in the surface and highlight after the trace. Pass `false` once the data is in, so the placeholder keeps only its outline until you remove it. Can change mid-trace. Set automatically inside a `ShimmerRevealGroup`. |
| `tracingComplete` | Set to `true` when the trace finishes. Never set back to `false`. |
| `content` | Optional detail drawn on the surface. |

### `ShimmerRevealGroup`

```swift
ShimmerRevealGroup(
    isLoaded: Bool,
    alignment: Alignment = .top,
    transition: AnyTransition = .opacity,
    animation: Animation? = .easeInOut(duration: 0.45),
    content: () -> Content,
    placeholder: () -> Placeholder
)
```

| Parameter | Description |
|---|---|
| `isLoaded` | Whether the data is ready. The group switches once this is `true` and every trace has finished. |
| `alignment` | How the content and the placeholder line up while they cross-fade. |
| `transition` | The transition used on both sides of the switch. |
| `animation` | The animation for the switch. `nil` switches instantly. |

### `shimmerReveal(isLoading:cornerRadius:animation:)`

```swift
func shimmerReveal(
    isLoading: Bool,
    cornerRadius: CGFloat,
    animation: Animation? = .easeInOut(duration: 0.45)
) -> some View
```

| Parameter | Description |
|---|---|
| `isLoading` | Whether the view's data is still loading. Setting it back to `true` plays the intro again. |
| `cornerRadius` | Corner radius of the placeholder. Match the view's own corners. |
| `animation` | The animation for the switch. `nil` switches instantly. |

### `ShimmerRevealStyle`

| Property | Dark default | What it does |
|---|---|---|
| `traceSpeed` | `800` | Pen speed in points per second. Longer borders take longer. |
| `minimumTraceDuration` | `0.4` | The shortest a trace may take, in seconds, so small shapes stay visible. |
| `lineWidth` | `1` | Width of the outline. |
| `traceColor` | `.white` | Color of the outline, which stays on as the border. |
| `traceOpacity` | `0.5` | Opacity of the outline. |
| `glowRadius` | `5` | Blur radius of the glow behind the outline. `0` turns it off. |
| `glowOpacity` | `0.6` | Opacity of the glow. |
| `handoffDuration` | `0.35` | Fade-in time of the surface after the trace, in seconds. |
| `surfaceColor` | `.white.opacity(0.08)` | Fill of the skeleton surface. |
| `borderColor` | `.white.opacity(0.12)` | Thin border under the outline. |
| `borderWidth` | `1` | Width of that border. `0` leaves it out. |
| `highlightColor` | `.white` | Color of the sweeping band (blended with `plusLighter`). |
| `highlightOpacity` | `0.25` | Opacity at the center of the band. |
| `highlightAngle` | `.degrees(20)` | Tilt of the band. |
| `highlightWidth` | `0.5` | Width of the band, as a fraction of the placeholder's width. |
| `shimmerDuration` | `1.4` | Seconds per sweep. |

Presets: `.dark` and `.light`.

### Style modifiers

| Modifier | Description |
|---|---|
| `.shimmerRevealStyle(_:)` | One style for every placeholder in the view. |
| `.shimmerRevealStyle(light:dark:)` | A style for each color scheme. |
| `.transformShimmerRevealStyle(_:)` | Change some properties of the inherited style. Calls stack. |

## Accessibility and performance

- **Reduce Motion** skips the trace and the sweep and shows a still, outlined
  skeleton. Completion is still reported, so gating keeps working.
- **VoiceOver** doesn't see placeholders. Describe the loading state on the
  containing screen.
- **Hit testing** is off, so placeholders never take taps meant for the views
  around them.
- **The glow** is the most expensive part of the trace. With many placeholders
  on screen, keep it on the largest and set `glowRadius = 0` on the rest.

## FAQ

**My data comes from a cache. Why do I still see the placeholder?**
The group lets the intro finish, so the screen never flashes a half-drawn
outline. At the default speed a phone-sized card takes about 1.4 s. Raise
`traceSpeed` to shorten it, or show the content directly when you know it's
cached:

```swift
if let cached {
    FeedList(items: cached)
} else {
    ShimmerRevealGroup(isLoaded: !items.isEmpty) { … } placeholder: { … }
}
```

**My app is dark only. How do I stop it switching to the light style?**
Call `.shimmerRevealStyle(.dark)` near the root of the screen.

**How is this different from `.redacted(reason: .placeholder)` or a shimmer modifier?**
Those dim or sweep over your real view. ShimmerReveal hides it behind a
placeholder with a deliberate start, the trace, and makes sure that intro plays
out before the content arrives. It draws around the view as a whole. It doesn't
turn each line of text inside it into a bar, the way `.redacted` does.

**Can I use it from UIKit?**
Yes. Host the placeholder in a `UIHostingController`.

## Demo app

Open `Demo/ShimmerRevealDemo.xcodeproj` (Xcode 27 or later) and run the
**ShimmerRevealDemo** scheme on iOS, macOS or visionOS. It links this package
from the parent folder, the same way an app would.

- **Feed**: a real screen built with `ShimmerRevealGroup`, with simulated
  network delays (instant, 1 s, 3 s, never).
- **Modifier**: `.shimmerReveal(isLoading:cornerRadius:)` on an avatar, text, a
  card and a button.
- **Playground**: every style property on a slider, with the code to reproduce
  what you see.
- **Sizes**: placeholders of several sizes, gated by hand with
  `tracingComplete`.

## Documentation

The package includes a DocC catalog with a getting-started guide and articles
on waiting for data and on styling. In Xcode, choose
**Product > Build Documentation**, or build it from the command line:

```sh
xcodebuild docbuild -scheme ShimmerReveal -destination 'generic/platform=iOS'
```

Changes between versions are listed in the [changelog](CHANGELOG.md).

## Apps using ShimmerReveal

| App | Where it's used |
|---|---|
| <img src=".github/assets/spacepaper-icon.png" width="20" alt=""> [SpacePaper: Live Wallpapers](https://apps.apple.com/gb/app/spacepaper-live-wallpapers/id6819883074) | Gallery placeholders while wallpapers load |

Using ShimmerReveal in your app? Open a pull request to add it here.

## Contributing

Bug reports and pull requests are welcome. For a large change, please open an
[issue](https://github.com/lucifer662607004/ShimmerReveal-iOS/issues) first so we
can agree on the approach.

Before you send a pull request, run the tests:

```sh
swift test
```

Then check your change in the demo app, in both light and dark mode.

## License

ShimmerReveal is available under the MIT license. See [LICENSE](LICENSE).

---

<p align="center">
  Made for <a href="https://apps.apple.com/gb/app/spacepaper-live-wallpapers/id6819883074">SpacePaper</a>.
  If ShimmerReveal is useful to you, give it a star and take a look at the app.
</p>
