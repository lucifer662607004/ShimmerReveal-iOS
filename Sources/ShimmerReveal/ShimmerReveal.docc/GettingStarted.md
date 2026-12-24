# Getting started

Add the package to your app and build your first loading placeholder.

## Add the package

In Xcode, choose **File > Add Package Dependencies…**, paste the repository
URL, and add the **ShimmerReveal** library to your app target.

In a `Package.swift`, add the package and the product:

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

Then import it where you need it:

```swift
import ShimmerReveal
```

## Cover a view while it loads

The quickest way to start is a modifier on the view that is loading:

```swift
ProfileCard(profile: profile ?? .placeholder)
    .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)
```

``SwiftUICore/View/shimmerReveal(isLoading:cornerRadius:animation:)``
hides the view, draws a placeholder of the same size over it, and fades to the
view once the data has arrived and the trace has finished. The view needs a
size while it loads, so give it sample data or a `frame`.

To lay out a skeleton with several parts, build it from
``ShimmerReveal/ShimmerReveal`` views as described below.

## Size the placeholder

A ``ShimmerReveal/ShimmerReveal`` fills the space it is offered, like a
`Color` or a `Shape`. Give it the size of the content it stands in for:

```swift
// A line of text
ShimmerReveal(cornerRadius: 9)
    .frame(width: 200, height: 18)

// A card
ShimmerReveal(cornerRadius: 20)
    .frame(height: 220)

// A round avatar: a corner radius of half the side
ShimmerReveal(cornerRadius: 28)
    .frame(width: 56, height: 56)
```

Matching the real layout matters: when the content fades in, nothing jumps.

## Add detail to the surface

Pass a view builder to draw detail on top of the skeleton surface, such as
the avatar and text lines of a list row. The detail fades in with the surface
after the trace, and the highlight sweeps over it:

```swift
ShimmerReveal(cornerRadius: 16) {
    HStack(spacing: 14) {
        Circle()
            .fill(.secondary.opacity(0.25))
            .frame(width: 44, height: 44)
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

## Build a skeleton screen

Lay out placeholders the way the real screen is laid out, then hand the whole
thing to a ``ShimmerRevealGroup``. See <doc:WaitingForData>.

## Accessibility

When Reduce Motion is on, placeholders skip the draw-on and the sweep, and
show a still outlined skeleton instead. They still report that tracing
finished, so ``ShimmerRevealGroup`` and the `tracingComplete` binding keep
working.

Placeholders are hidden from VoiceOver. Tell VoiceOver users that the screen
is loading, for example with an accessibility label on the container.
