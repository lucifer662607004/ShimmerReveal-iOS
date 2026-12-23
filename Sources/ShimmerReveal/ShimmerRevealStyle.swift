//
//  ShimmerRevealStyle.swift
//  ShimmerReveal
//

import SwiftUI

/// The appearance and timing of every ``ShimmerReveal`` in a view hierarchy.
///
/// A style is a plain value: start from a preset and change what you need.
///
/// ```swift
/// var style = ShimmerRevealStyle.dark
/// style.traceSpeed = 1200
/// style.glowRadius = 0
///
/// SkeletonPage()
///     .shimmerRevealStyle(style)
/// ```
///
/// You don't have to pass a style at all. By default, placeholders use
/// ``light`` in light mode and ``dark`` in dark mode. To change one property
/// while keeping that light/dark behavior, use
/// ``SwiftUICore/View/transformShimmerRevealStyle(_:)``.
///
/// ## Topics
///
/// ### Presets
/// - ``dark``
/// - ``light``
///
/// ### Creating a style
/// - ``init(traceSpeed:minimumTraceDuration:lineWidth:traceColor:traceOpacity:glowRadius:glowOpacity:handoffDuration:surfaceColor:borderColor:borderWidth:highlightColor:highlightOpacity:highlightAngle:highlightWidth:shimmerDuration:)``
///
/// ### Tracing phase
/// - ``traceSpeed``
/// - ``minimumTraceDuration``
/// - ``lineWidth``
/// - ``traceColor``
/// - ``traceOpacity``
/// - ``glowRadius``
/// - ``glowOpacity``
///
/// ### Hand-off
/// - ``handoffDuration``
///
/// ### Shimmering phase
/// - ``surfaceColor``
/// - ``borderColor``
/// - ``borderWidth``
/// - ``highlightColor``
/// - ``highlightOpacity``
/// - ``highlightAngle``
/// - ``highlightWidth``
/// - ``shimmerDuration``
public struct ShimmerRevealStyle: Hashable, Sendable {

    // MARK: Tracing phase

    /// How fast the outline draws itself on, in points per second.
    ///
    /// The speed stays the same for every placeholder, so a placeholder with a
    /// longer border takes longer to trace. At the default `800`, a 360 × 220
    /// card with 24-point corners traces in about 1.4 seconds.
    public var traceSpeed: CGFloat

    /// The shortest time a trace may take, in seconds.
    ///
    /// Without a floor, small shapes like text-line bars would trace in one or
    /// two frames at a high ``traceSpeed``.
    public var minimumTraceDuration: Double

    /// The width of the traced outline, in points.
    public var lineWidth: CGFloat

    /// The color of the traced outline. The outline stays on as the border
    /// once the placeholder starts shimmering.
    public var traceColor: Color

    /// The opacity of the traced outline, from `0` to `1`.
    public var traceOpacity: Double

    /// The blur radius of the soft glow behind the outline, in points.
    ///
    /// Set it to `0` to turn the glow off. The glow is the most expensive part
    /// of the trace, so turning it off on small placeholders helps when many
    /// are on screen at once.
    public var glowRadius: CGFloat

    /// The opacity of the glow, from `0` to `1`. `0` turns the glow off.
    public var glowOpacity: Double

    // MARK: Hand-off

    /// How long the surface, border and highlight take to fade in after the
    /// trace finishes, in seconds.
    public var handoffDuration: Double

    // MARK: Shimmering phase

    /// The fill of the skeleton surface.
    public var surfaceColor: Color

    /// The color of the thin border that fades in under the outline. Use
    /// `.clear`, or set ``borderWidth`` to `0`, to leave it out.
    public var borderColor: Color

    /// The width of the border under the outline, in points. `0` leaves it
    /// out.
    public var borderWidth: CGFloat

    /// The color of the diagonal highlight band. The band uses the
    /// `plusLighter` blend mode, so it brightens whatever is under it.
    public var highlightColor: Color

    /// The opacity at the center of the highlight band, from `0` to `1`.
    public var highlightOpacity: Double

    /// How far the highlight band leans away from vertical.
    public var highlightAngle: Angle

    /// The width of the highlight band, as a fraction of the placeholder's
    /// width.
    public var highlightWidth: CGFloat

    /// How long one pass of the highlight band takes, in seconds.
    public var shimmerDuration: Double

    // MARK: Creating a style

    /// Creates a style. Any value you leave out matches ``dark``.
    public init(
        traceSpeed: CGFloat = 800,
        minimumTraceDuration: Double = 0.4,
        lineWidth: CGFloat = 1,
        traceColor: Color = .white,
        traceOpacity: Double = 0.5,
        glowRadius: CGFloat = 5,
        glowOpacity: Double = 0.6,
        handoffDuration: Double = 0.35,
        surfaceColor: Color = .white.opacity(0.08),
        borderColor: Color = .white.opacity(0.12),
        borderWidth: CGFloat = 1,
        highlightColor: Color = .white,
        highlightOpacity: Double = 0.25,
        highlightAngle: Angle = .degrees(20),
        highlightWidth: CGFloat = 0.5,
        shimmerDuration: Double = 1.4
    ) {
        self.traceSpeed = traceSpeed
        self.minimumTraceDuration = minimumTraceDuration
        self.lineWidth = lineWidth
        self.traceColor = traceColor
        self.traceOpacity = traceOpacity
        self.glowRadius = glowRadius
        self.glowOpacity = glowOpacity
        self.handoffDuration = handoffDuration
        self.surfaceColor = surfaceColor
        self.borderColor = borderColor
        self.borderWidth = borderWidth
        self.highlightColor = highlightColor
        self.highlightOpacity = highlightOpacity
        self.highlightAngle = highlightAngle
        self.highlightWidth = highlightWidth
        self.shimmerDuration = shimmerDuration
    }

    // MARK: Presets

    /// White outline and translucent white surface, for dark backgrounds.
    public static let dark = ShimmerRevealStyle()

    /// Dark outline and translucent gray surface, for light backgrounds.
    public static let light = ShimmerRevealStyle(
        traceColor: .black,
        traceOpacity: 0.3,
        glowOpacity: 0.25,
        surfaceColor: .black.opacity(0.07),
        borderColor: .black.opacity(0.08),
        highlightColor: .white,
        highlightOpacity: 0.7
    )

    /// `true` when the outline should get a blurred glow pass.
    var drawsGlow: Bool { glowRadius > 0 && glowOpacity > 0 }

    /// `true` when the border under the outline should be drawn.
    var drawsBorder: Bool { borderWidth > 0 }
}
