//
//  ShimmerRevealGroup.swift
//  ShimmerReveal
//

import SwiftUI

/// Shows a placeholder made of ``ShimmerReveal`` views until your data has
/// loaded and every placeholder has finished tracing, then fades to the real
/// content.
///
/// ```swift
/// struct FeedScreen: View {
///     @State private var items: [Item] = []
///
///     var body: some View {
///         ScrollView {
///             ShimmerRevealGroup(isLoaded: !items.isEmpty) {
///                 FeedList(items: items)
///             } placeholder: {
///                 VStack(spacing: 16) {
///                     ShimmerReveal(cornerRadius: 20).frame(height: 220)
///                     ShimmerReveal(cornerRadius: 9).frame(width: 160, height: 18)
///                 }
///             }
///         }
///         .task { items = await loadItems() }
///     }
/// }
/// ```
///
/// The group switches only when both of these are true:
///
/// - `isLoaded` is `true`.
/// - Every ``ShimmerReveal`` inside `placeholder` has finished tracing.
///
/// So the intro always plays in full, even when the data comes from a cache in
/// a few milliseconds. When the network is slow, the placeholders keep
/// shimmering until the data arrives.
///
/// Once `isLoaded` is `true`, placeholders that finish tracing keep their
/// outline instead of starting to shimmer, because they are about to fade out.
///
/// If `isLoaded` goes back to `false`, for example when the user clears the
/// list, the group shows a fresh placeholder and the trace plays again.
///
/// The placeholder should contain at least one ``ShimmerReveal``. With none,
/// the group switches as soon as `isLoaded` is `true`.
///
/// ## Topics
///
/// ### Creating a group
/// - ``init(isLoaded:alignment:transition:animation:content:placeholder:)``
public struct ShimmerRevealGroup<Content: View, Placeholder: View>: View {

    private let isLoaded: Bool
    private let alignment: Alignment
    private let transition: AnyTransition
    private let animation: Animation?
    private let content: Content
    private let placeholder: Placeholder

    /// The latest progress the placeholder reported.
    @State private var progress = ShimmerRevealProgress()
    @State private var showsContent = false
    /// Counts the loads, to give each one a new placeholder.
    @State private var generation = 0

    /// Creates a group that shows `placeholder` until the data has loaded and
    /// the placeholder has finished tracing, then shows `content`.
    ///
    /// - Parameters:
    ///   - isLoaded: Whether the data that `content` needs is ready.
    ///   - alignment: How the placeholder and the content line up while they
    ///     cross-fade. The default, `.top`, suits a scrolling page.
    ///   - transition: How the placeholder leaves and the content arrives.
    ///   - animation: The animation for the switch. Pass `nil` to switch
    ///     without animating.
    ///   - content: The real content.
    ///   - placeholder: The loading layout, built from ``ShimmerReveal``
    ///     views.
    public init(
        isLoaded: Bool,
        alignment: Alignment = .top,
        transition: AnyTransition = .opacity,
        animation: Animation? = .easeInOut(duration: 0.45),
        @ViewBuilder content: () -> Content,
        @ViewBuilder placeholder: () -> Placeholder
    ) {
        self.isLoaded = isLoaded
        self.alignment = alignment
        self.transition = transition
        self.animation = animation
        self.content = content()
        self.placeholder = placeholder()
    }

    public var body: some View {
        ZStack(alignment: alignment) {
            if showsContent {
                content
                    .transition(transition)
            } else {
                placeholder
                    .environment(\.shimmerRevealGroupIsLoaded, isLoaded)
                    // Mark the value as reported, so that a placeholder with
                    // no ShimmerReveal in it still produces a value that
                    // differs from the key's default.
                    .transformPreference(ShimmerRevealProgressKey.self) { $0.isReported = true }
                    .onPreferenceChange(ShimmerRevealProgressKey.self) { [$progress] newValue in
                        $progress.wrappedValue = newValue
                    }
                    // A new identity per load. If loading restarts during the
                    // fade-out, SwiftUI could otherwise bring back the old
                    // placeholder, whose progress never changes again, and the
                    // content would never appear.
                    .id(generation)
                    .transition(transition)
            }
        }
        .onChange(of: progress) { _, _ in update() }
        .onChange(of: isLoaded) { _, loaded in
            if loaded {
                update()
            } else if showsContent {
                // Start over: the next placeholder has to report again.
                generation += 1
                progress = ShimmerRevealProgress()
                withAnimation(animation) { showsContent = false }
            }
        }
        .onAppear(perform: update)
    }

    private func update() {
        guard !showsContent, isLoaded, progress.isComplete else { return }
        withAnimation(animation) { showsContent = true }
    }
}

// MARK: - Progress reporting

/// How many placeholders are in a subtree, and how many have finished
/// tracing. Each ``ShimmerReveal`` adds itself; ``ShimmerRevealGroup`` reads
/// the total.
struct ShimmerRevealProgress: Equatable, Sendable {
    var total = 0
    var traced = 0
    /// Set by the group, so that a reported value is never equal to the
    /// key's default.
    var isReported = false

    /// `true` once the group has heard from its placeholder and every
    /// placeholder in it has finished tracing.
    var isComplete: Bool { isReported && traced >= total }
}

struct ShimmerRevealProgressKey: PreferenceKey {
    static let defaultValue = ShimmerRevealProgress()

    static func reduce(value: inout ShimmerRevealProgress, nextValue: () -> ShimmerRevealProgress) {
        let next = nextValue()
        value.total += next.total
        value.traced += next.traced
        value.isReported = value.isReported || next.isReported
    }
}
