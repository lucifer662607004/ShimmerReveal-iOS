//
//  ShimmerRevealModifier.swift
//  ShimmerReveal
//

import SwiftUI

extension View {

    /// Covers this view with a ``ShimmerReveal`` while it loads, then fades to
    /// the view.
    ///
    /// ```swift
    /// ProfileCard(profile: profile ?? .placeholder)
    ///     .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)
    /// ```
    ///
    /// The placeholder always has the size of the view it covers, so nothing
    /// jumps when the view appears. While the view is loading it is invisible,
    /// but it still takes part in layout. Give it sample data or a `frame` so
    /// that it has a size before the real data arrives.
    ///
    /// When `isLoading` turns `false`, the placeholder finishes tracing before
    /// the view fades in, so a fast load doesn't cut the intro short. A
    /// placeholder that is already shimmering fades out right away. If the view
    /// had no size while it was loading, nothing was drawn, so the view fades
    /// in without waiting.
    ///
    /// If `isLoading` is `false` when the view first appears, there is no
    /// placeholder and no intro. Rows that scroll back into a lazy stack with
    /// their data already loaded just show it. If `isLoading` turns `true`
    /// again later, a fresh placeholder appears and the intro plays again.
    ///
    /// The view exists the whole time, so its `task` and `onAppear` run while
    /// it is still covered. To build the content only once the data is there,
    /// or to show a skeleton with several parts, use ``ShimmerRevealGroup``.
    ///
    /// Colors and timing come from the ``ShimmerRevealStyle`` in the
    /// environment, so put style modifiers after this one:
    ///
    /// ```swift
    /// ProfileCard(profile: profile ?? .placeholder)
    ///     .shimmerReveal(isLoading: profile == nil, cornerRadius: 16)
    ///     .transformShimmerRevealStyle { $0.traceSpeed = 1900 }
    /// ```
    ///
    /// - Parameters:
    ///   - isLoading: Whether the data this view needs is still loading.
    ///   - cornerRadius: The corner radius of the placeholder. Match the
    ///     view's own corners.
    ///   - animation: The animation for the switch between the placeholder and
    ///     the view. Pass `nil` to switch without animating.
    public func shimmerReveal(
        isLoading: Bool,
        cornerRadius: CGFloat,
        animation: Animation? = .easeInOut(duration: 0.45)
    ) -> some View {
        modifier(ShimmerRevealModifier(
            isLoading: isLoading,
            cornerRadius: cornerRadius,
            animation: animation
        ))
    }
}

struct ShimmerRevealModifier: ViewModifier {

    private let isLoading: Bool
    private let cornerRadius: CGFloat
    private let animation: Animation?

    @State private var cover: ShimmerRevealCover

    init(isLoading: Bool, cornerRadius: CGFloat, animation: Animation?) {
        self.isLoading = isLoading
        self.cornerRadius = cornerRadius
        self.animation = animation
        self._cover = State(initialValue: ShimmerRevealCover(isLoading: isLoading))
    }

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: Bool.self, of: { $0.size.width > 0 && $0.size.height > 0 }) {
                cover.hasSize = $0
            }
            .opacity(cover.isVisible ? 0 : 1)
            .allowsHitTesting(!cover.isVisible)
            .accessibilityHidden(cover.isVisible)
            .overlay {
                if cover.isVisible {
                    ShimmerReveal(
                        cornerRadius: cornerRadius,
                        isShimmerEnabled: isLoading,
                        tracingComplete: $cover.hasTraced
                    )
                    // A new identity per load. If loading restarts during the
                    // fade-out, SwiftUI could otherwise bring back the old
                    // placeholder, whose trace is over and never reports again.
                    .id(cover.generation)
                    .transition(.opacity)
                }
            }
            .onChange(of: isLoading) { _, isLoading in
                withAnimation(animation) { cover.loadingChanged(to: isLoading) }
            }
            .onChange(of: cover.hasTraced) { _, hasTraced in
                guard hasTraced else { return }
                withAnimation(animation) { cover.uncoverIfReady(isLoading: isLoading) }
            }
    }
}

/// Decides when the placeholder of ``ShimmerRevealModifier`` covers its view.
struct ShimmerRevealCover: Equatable, Sendable {
    /// Whether the placeholder is showing.
    private(set) var isVisible: Bool
    /// Counts the loads, to give each one a new placeholder.
    private(set) var generation = 0
    /// Whether the current placeholder has finished tracing.
    var hasTraced = false
    /// Whether the covered view has a size. A placeholder can't trace
    /// without one.
    var hasSize = false

    /// A view that has already loaded when it first appears is never covered.
    init(isLoading: Bool) {
        isVisible = isLoading
    }

    mutating func loadingChanged(to isLoading: Bool) {
        if !isLoading {
            uncoverIfReady(isLoading: false)
        } else if !isVisible {
            generation += 1
            hasTraced = false
            isVisible = true
        }
        // Otherwise loading restarted while the placeholder was still tracing:
        // let it carry on.
    }

    /// Hides the placeholder once the data is in and the trace is over. With
    /// no size there is no trace to wait for.
    mutating func uncoverIfReady(isLoading: Bool) {
        guard isVisible, !isLoading, hasTraced || !hasSize else { return }
        isVisible = false
    }
}
