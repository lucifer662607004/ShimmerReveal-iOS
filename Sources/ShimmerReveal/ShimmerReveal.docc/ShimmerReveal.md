# ``ShimmerReveal``

A two-phase SwiftUI loading placeholder: the outline draws itself on, then
the skeleton shimmers until your data is ready.

## Overview

A ``ShimmerReveal/ShimmerReveal`` placeholder starts empty. A thin, glowing
outline draws itself around its rounded rectangle at a constant pen speed, so
bigger placeholders take longer. When the outline closes, a translucent
surface fades in under it and a diagonal highlight starts to sweep across,
looping until you replace the placeholder with real content.

```swift
import ShimmerReveal

ShimmerReveal(cornerRadius: 16)
    .frame(height: 120)
```

To cover a view while it loads, add one modifier:

```swift
ProfileCard(profile: profile ?? .placeholder)
    .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)
```

For a whole screen, ``ShimmerRevealGroup`` handles the switch to real content.
It waits until your data has loaded **and** every placeholder has finished
tracing, so the intro never gets cut off, then cross-fades to the content.

```swift
ShimmerRevealGroup(isLoaded: !items.isEmpty) {
    FeedList(items: items)
} placeholder: {
    FeedSkeleton()
}
```

Placeholders follow the color scheme out of the box. Change their look for a
whole screen with ``SwiftUICore/View/shimmerRevealStyle(_:)`` or
``SwiftUICore/View/transformShimmerRevealStyle(_:)``.

The package has no dependencies and runs on iOS 17, macOS 14, tvOS 17,
watchOS 10, visionOS 1 and later.

## Topics

### Essentials
- <doc:GettingStarted>
- ``SwiftUICore/View/shimmerReveal(isLoading:cornerRadius:animation:)``
- ``ShimmerReveal/ShimmerReveal``

### Switching to real content
- <doc:WaitingForData>
- ``ShimmerRevealGroup``

### Appearance
- <doc:Styling>
- ``ShimmerRevealStyle``
- ``SwiftUICore/View/shimmerRevealStyle(_:)``
- ``SwiftUICore/View/shimmerRevealStyle(light:dark:)``
- ``SwiftUICore/View/transformShimmerRevealStyle(_:)``
