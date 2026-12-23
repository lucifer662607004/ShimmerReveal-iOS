//
//  ShimmerReveal.swift
//  ShimmerReveal
//
//  A loading placeholder in two phases:
//
//    1. Tracing     — a thin outline draws itself around the rounded
//                     rectangle, once, at a constant pen speed. A longer
//                     border takes longer. The inside stays transparent.
//    2. Shimmering  — the outline stays as the border. The skeleton surface
//                     and a diagonal highlight fade in under it, and the
//                     highlight loops until the view goes away.
//
//  There is no phase that reveals the real content. When the data is ready,
//  the parent replaces the placeholder with the real view (or lets
//  `ShimmerRevealGroup` do it), so the placeholder never has to match the
//  real content's size.
//

import SwiftUI

/// A loading placeholder whose outline draws itself on, then shimmers until
/// you replace it with real content.
///
/// The placeholder fills the space it is offered, so give it a size with
/// `frame`:
///
/// ```swift
/// ShimmerReveal(cornerRadius: 16)
///     .frame(height: 120)
/// ```
///
/// It goes through two phases:
///
/// 1. **Tracing.** A thin outline draws itself around the rounded rectangle,
///    once. The pen speed is the same for every placeholder, so larger
///    placeholders take longer.
/// 2. **Shimmering.** The outline stays as the border, and a translucent
///    surface with a diagonal highlight fades in under it. The highlight loops
///    until the placeholder is removed.
///
/// To show the real content, remove the placeholder. Use a
/// ``ShimmerRevealGroup`` to wait for both your data and the trace before
/// switching, or watch ``init(cornerRadius:isShimmerEnabled:tracingComplete:content:)``'s
/// `tracingComplete` binding and switch yourself.
///
/// Colors and timing come from the ``ShimmerRevealStyle`` in the environment.
/// See ``SwiftUICore/View/shimmerRevealStyle(_:)``.
///
/// When Reduce Motion is on, the placeholder skips both animations and shows a
/// still outlined skeleton. It still reports that tracing finished, so code
/// that waits for it keeps working.
///
/// The placeholder is hidden from accessibility. Describe the loading state
/// on the screen that contains it.
///
/// ## Topics
///
/// ### Creating a placeholder
/// - ``init(cornerRadius:isShimmerEnabled:tracingComplete:)``
/// - ``init(cornerRadius:isShimmerEnabled:tracingComplete:content:)``
public struct ShimmerReveal<Content: View>: View {

    private let cornerRadius: CGFloat
    private let isShimmerEnabled: Bool
    @Binding private var tracingComplete: Bool
    private let content: Content

    @Environment(\.shimmerRevealStyleSource) private var styleSource
    @Environment(\.shimmerRevealGroupIsLoaded) private var groupIsLoaded
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var size: CGSize = .zero
    @State private var hasStarted = false
    @State private var phase: RevealPhase = .tracing
    /// 0 → 1 draws the outline on. Stays at 1 afterwards.
    @State private var traceProgress: CGFloat = 0
    /// Fades in the surface, the content and the border.
    @State private var revealOpacity: Double = 0
    /// Set when the trace animation completes. Whether to shimmer is decided
    /// in `onChange(of: traceDone)`, not in the completion closure. That
    /// closure holds the view as it was when the trace began, so it would
    /// read a stale `isShimmerEnabled` if the data arrived mid-trace.
    @State private var traceDone = false

    /// Creates a placeholder that shows detail on top of the skeleton surface.
    ///
    /// The detail fades in with the surface after the trace, and the highlight
    /// passes over it:
    ///
    /// ```swift
    /// ShimmerReveal(cornerRadius: 16) {
    ///     HStack(spacing: 14) {
    ///         Circle().fill(.white.opacity(0.12)).frame(width: 52, height: 52)
    ///         VStack(alignment: .leading, spacing: 8) {
    ///             Capsule().fill(.white.opacity(0.12)).frame(height: 14)
    ///             Capsule().fill(.white.opacity(0.12)).frame(width: 140, height: 12)
    ///         }
    ///     }
    ///     .padding(14)
    /// }
    /// .frame(height: 80)
    /// ```
    ///
    /// - Parameters:
    ///   - cornerRadius: The corner radius of the outline and the surface.
    ///   - isShimmerEnabled: Whether to fade in the surface and the highlight
    ///     after the trace. Pass `false` once your data has arrived: the
    ///     placeholder then keeps only its outline until you remove it, instead
    ///     of starting an animation that is about to be faded out. You can
    ///     change this mid-trace; the value at the end of the trace counts.
    ///     Inside a ``ShimmerRevealGroup`` this happens automatically.
    ///   - tracingComplete: Set to `true` when the trace finishes. It is never
    ///     set back to `false`; a new placeholder starts a new trace.
    ///   - content: Detail drawn on top of the skeleton surface.
    public init(
        cornerRadius: CGFloat,
        isShimmerEnabled: Bool = true,
        tracingComplete: Binding<Bool> = .constant(false),
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.isShimmerEnabled = isShimmerEnabled
        self._tracingComplete = tracingComplete
        self.content = content()
    }

    public var body: some View {
        let style = styleSource.resolved(for: colorScheme)

        ZStack {
            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(style.surfaceColor)
                content
            }
            .modifier(ShimmerSweep(
                isActive: phase == .shimmering && !reduceMotion,
                style: style,
                cornerRadius: cornerRadius
            ))
            .opacity(revealOpacity)

            if style.drawsBorder {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(style.borderColor, lineWidth: style.borderWidth)
                    .opacity(revealOpacity)
            }

            // The outline draws on while tracing and stays as the border
            // while shimmering. It never fades out.
            traceOutline(style: style)
                .opacity(style.traceOpacity)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .transformPreference(ShimmerRevealProgressKey.self) { [traceDone] progress in
            progress.total += 1
            if traceDone { progress.traced += 1 }
        }
        .onGeometryChange(for: CGSize.self, of: { $0.size }) { size = $0 }
        .onChange(of: size) { _, _ in startIfReady(style: style) }
        .onAppear { startIfReady(style: style) }
        // onChange closures are rebuilt on every body evaluation, so this one
        // sees the current `isShimmerEnabled` and binding even when they
        // changed mid-trace.
        .onChange(of: traceDone) { _, done in
            guard done else { return }
            tracingComplete = true
            if isShimmerEnabled && !groupIsLoaded {
                withAnimation(.easeInOut(duration: style.handoffDuration)) {
                    phase = .shimmering
                    revealOpacity = 1
                }
            }
            // Otherwise keep the drawn outline: the parent is about to
            // replace this placeholder.
        }
    }

    private func startIfReady(style: ShimmerRevealStyle) {
        guard !hasStarted else { return }

        if reduceMotion {
            // No draw-on and no sweep: show the still outlined skeleton, and
            // still report that tracing finished.
            hasStarted = true
            traceProgress = 1
            revealOpacity = 1
            phase = .shimmering
            traceDone = true
            return
        }

        // The duration depends on the perimeter, so wait for a real size.
        guard size.width > 0, size.height > 0 else { return }
        hasStarted = true

        let duration = TraceTiming.duration(
            for: size,
            cornerRadius: cornerRadius,
            speed: style.traceSpeed,
            minimum: style.minimumTraceDuration
        )
        withAnimation(.linear(duration: duration)) {
            traceProgress = 1
        } completion: {
            traceDone = true
        }
    }

    /// The draw-on outline. `trim` needs a `Shape`, so this insets the shape
    /// by half the line width instead of using `strokeBorder`, which keeps the
    /// stroke inside the bounds. A blurred copy underneath makes the glow.
    private func traceOutline(style: ShimmerRevealStyle) -> some View {
        let path = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .inset(by: style.lineWidth / 2)
            .trim(from: 0, to: traceProgress)
        return ZStack {
            if style.drawsGlow {
                path
                    .stroke(style.traceColor, style: StrokeStyle(lineWidth: style.lineWidth * 2.5, lineCap: .round))
                    .blur(radius: style.glowRadius)
                    .opacity(style.glowOpacity)
            }
            path
                .stroke(style.traceColor, style: StrokeStyle(lineWidth: style.lineWidth, lineCap: .round))
        }
    }
}

extension ShimmerReveal where Content == EmptyView {
    /// Creates a plain placeholder: an outline and a skeleton surface, with no
    /// detail on top.
    ///
    /// ```swift
    /// ShimmerReveal(cornerRadius: 9)
    ///     .frame(width: 200, height: 18)  // a line of text
    /// ```
    ///
    /// - Parameters:
    ///   - cornerRadius: The corner radius of the outline and the surface.
    ///   - isShimmerEnabled: Whether to fade in the surface and the highlight
    ///     after the trace. Pass `false` once your data has arrived. Inside a
    ///     ``ShimmerRevealGroup`` this happens automatically.
    ///   - tracingComplete: Set to `true` when the trace finishes.
    public init(
        cornerRadius: CGFloat,
        isShimmerEnabled: Bool = true,
        tracingComplete: Binding<Bool> = .constant(false)
    ) {
        self.init(
            cornerRadius: cornerRadius,
            isShimmerEnabled: isShimmerEnabled,
            tracingComplete: tracingComplete
        ) {
            EmptyView()
        }
    }
}

/// The two phases of a ``ShimmerReveal``.
enum RevealPhase: Sendable {
    /// The outline is drawing on. The surface is hidden.
    case tracing
    /// The outline stays; the surface, border and highlight are showing.
    case shimmering
}
