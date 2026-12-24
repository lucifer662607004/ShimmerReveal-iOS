# Waiting for data

Switch from placeholders to real content without cutting the intro short.

## Overview

A placeholder has no "reveal" phase. When your data is ready, you remove the
placeholder and show the real view. The only question is *when*.

Switching as soon as the data arrives looks broken when the data is fast: a
cache hit would remove the placeholders a few milliseconds into their trace.
So switch when **both** are true:

- the data has loaded, and
- every placeholder has finished tracing.

Whichever finishes last decides. A fast load still plays the whole intro; a
slow one keeps the placeholders shimmering until the data arrives.

## Use the modifier for one view

``SwiftUICore/View/shimmerReveal(isLoading:cornerRadius:animation:)``
applies this rule to a single view:

```swift
ProfileCard(profile: profile ?? .placeholder)
    .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)
```

Each view switches by itself. A view that has already loaded when it first
appears shows at once, without the intro, so rows that scroll back into a lazy
stack don't replay it.

## Use a group for a whole screen

``ShimmerRevealGroup`` waits for a whole skeleton and switches all of it
together:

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

Every ``ShimmerReveal/ShimmerReveal`` inside `placeholder` reports its
progress to the group, however deeply it is nested, including inside scroll
views and stacks. Placeholders in a `LazyVStack` or `LazyVGrid` only count once
they have been created, which is what you want: off-screen placeholders don't
hold up the switch.

The group also tells its placeholders when `isLoaded` turns `true`. A
placeholder that finishes tracing after that keeps its outline and doesn't
start shimmering, because it is about to fade out.

When `isLoaded` goes back to `false`, the group shows a fresh placeholder and
the intro plays again.

### Customize the switch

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

### Handle errors

The group only knows "loaded" and "not loaded". Show an error state outside
it:

```swift
if let error = model.error {
    ErrorView(error: error, retry: model.reload)
} else {
    ShimmerRevealGroup(isLoaded: model.items != nil) {
        List(model.items ?? []) { ItemRow(item: $0) }
    } placeholder: {
        Skeleton()
    }
}
```

## Switch yourself

If you need more control, watch the `tracingComplete` binding of
``ShimmerReveal/ShimmerReveal/init(cornerRadius:isShimmerEnabled:tracingComplete:)``.
It turns `true` when that placeholder's trace finishes.

The pen speed is the same for every placeholder, so the one with the longest
border finishes last. Binding just that one is enough to know they have all
finished:

```swift
@State private var items: [Item] = []
@State private var traced = false

var body: some View {
    Group {
        if !items.isEmpty && traced {
            FeedList(items: items)
        } else {
            VStack {
                // The largest placeholder finishes last.
                ShimmerReveal(
                    cornerRadius: 24,
                    isShimmerEnabled: items.isEmpty,
                    tracingComplete: $traced
                )
                .frame(height: 220)

                ShimmerReveal(cornerRadius: 18, isShimmerEnabled: items.isEmpty)
                    .frame(height: 72)
            }
        }
    }
    .animation(.easeInOut(duration: 0.45), value: traced)
    .animation(.easeInOut(duration: 0.45), value: items.isEmpty)
    .task { items = await loadItems() }
}
```

Passing `isShimmerEnabled: items.isEmpty` does what the group does
automatically: once the data is in, a placeholder that finishes tracing keeps
its outline instead of starting to shimmer. The value can change mid-trace;
the value when the trace ends is the one that counts.

The binding is never set back to `false`. To play the intro again, create a
new placeholder, for example by removing it and adding it back, or by
changing its `id`, and reset your flag yourself.
