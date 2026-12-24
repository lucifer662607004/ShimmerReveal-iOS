//
//  ShimmerSweep.swift
//  ShimmerReveal
//
//  The highlight band that loops across a placeholder while it shimmers.
//

import SwiftUI

/// Sweeps a diagonal gradient band across the content, clipped to a rounded
/// rectangle.
///
/// The loop is a single `repeatForever` animation that runs on the render
/// server. The body is not re-evaluated on every frame. The band leaves the
/// view completely before the value wraps, so the restart can't be seen.
struct ShimmerSweep: ViewModifier {
    /// Whether the band is moving. When `false` the content shows unchanged.
    var isActive: Bool
    var style: ShimmerRevealStyle
    var cornerRadius: CGFloat

    /// Goes from 0 to 1 over one pass.
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                if isActive {
                    GeometryReader { geo in
                        let width = geo.size.width
                        let band = width * max(0, style.highlightWidth)
                        let length = Self.bandLength(
                            height: geo.size.height, bandWidth: band, angle: style.highlightAngle
                        )
                        // From fully past the leading edge to fully past the
                        // trailing edge.
                        let x = -band + (width + band * 2) * phase
                        LinearGradient(
                            stops: [
                                .init(color: style.highlightColor.opacity(0), location: 0),
                                .init(color: style.highlightColor.opacity(style.highlightOpacity), location: 0.5),
                                .init(color: style.highlightColor.opacity(0), location: 1),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        // Longer than the view is tall, and shifted up to
                        // center it. GeometryReader pins children to the top
                        // leading corner, so without the shift the tilted band
                        // would miss the top corner.
                        .frame(width: band, height: length)
                        .rotationEffect(style.highlightAngle)
                        .offset(x: x, y: (geo.size.height - length) / 2)
                        .blendMode(.plusLighter)
                    }
                    .allowsHitTesting(false)
                }
            }
            // The placeholder's outline is always a rounded rectangle, so a
            // shape mask gives the same result as masking with the content,
            // and costs much less when a page holds many placeholders.
            .mask {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            }
            .onChange(of: isActive) { _, nowActive in
                if nowActive { startLoop() }
            }
            .onAppear {
                if isActive { startLoop() }
            }
    }

    /// How long the band has to be for its tilted ends to stay outside the
    /// view. Tilting a band of width `w` by `θ` drops one corner of each end by
    /// `w · sin θ`, so a wide band on a short view needs far more than the
    /// view's height.
    nonisolated static func bandLength(height: CGFloat, bandWidth: CGFloat, angle: Angle) -> CGFloat {
        let sine = abs(sin(angle.radians))
        // Keeps the length finite for a band that lies nearly flat.
        let cosine = max(0.1, abs(cos(angle.radians)))
        return max(height * 2, (height + bandWidth * sine) / cosine)
    }

    private func startLoop() {
        phase = 0
        withAnimation(.linear(duration: style.shimmerDuration).repeatForever(autoreverses: false)) {
            phase = 1
        }
    }
}
